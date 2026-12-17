/* EMU1000 0.01 — simulador do CCE MC-1000 para Windows 32 bits.
 * Marcelo Coelho Silva.
 * Janela, menus, player de fita do simulador, teclado/joystick,
 * audio waveOut, impressora RAW, serial COM, configuracao .ini.
 * Velocidade fiel: Z80 a 3.579545 MHz, quadros de ~59,92 Hz. */
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <mmsystem.h>
#include <winspool.h>
#include <commdlg.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include "machine.h"

#define EMU_VERSION "0.01"
#define EMU_AUTHOR "Marcelo Coelho Silva"

enum {
    ID_RESET_COLD = 100, ID_RESET_WARM, ID_EXIT, ID_ABOUT,
    ID_EXP_IP1000, ID_EXP_EM1000, ID_EXP_PL48,
    ID_JOY_ON, ID_AUDIO_ON, ID_VOL_UP, ID_VOL_DOWN,
    ID_PS2_FEED, ID_PS2_ONLY,
    ID_TAPE_INSERT, ID_TAPE_EJECT, ID_TAPE_PLAY, ID_TAPE_RECORD,
    ID_TAPE_STOP, ID_TAPE_REW, ID_TAPE_FF,
    ID_PRINT_FLUSH, ID_PRINT_FILE,
    ID_SERIAL_BASE = 200, /* 200=nenhuma 201=loopback 202..217=COM1..16 */
    ID_BTN_PLAY = 300, ID_BTN_REC, ID_BTN_STOP, ID_BTN_REW,
    ID_BTN_FF, ID_BTN_INS, ID_BTN_EJ
};

static Machine m;
static HWND hwnd;
static char base_dir[MAX_PATH];
static char ini_path[MAX_PATH];
static int cfg_joy = 1, cfg_audio = 1, cfg_volume = 70;
static int cfg_ps2_feed = 1, cfg_ps2_only = 0;
static int cfg_serial = 0; /* 0 nenhuma, 1 loopback, 2..17 COM1..16 */
static int cfg_print_file = 0;
static DWORD splash_until;
static HANDLE serial_h = INVALID_HANDLE_VALUE;
static int serial_baud_applied = 0, serial_lcr_applied = -1;
static DWORD print_last_change = 0;
static int print_last_len = 0;

/* audio */
static HWAVEOUT wave_out = NULL;
#define ABUF_N 4
#define ABUF_SAMPLES 2048
static WAVEHDR abuf_hdr[ABUF_N];
static int16_t abuf_data[ABUF_N][ABUF_SAMPLES];

static void path_join(char *out, const char *sub) {
    snprintf(out, MAX_PATH, "%s\\%s", base_dir, sub);
}
static int cfg_get(const char *key, int def) {
    return GetPrivateProfileIntA("emu1000", key, def, ini_path);
}
static void cfg_set(const char *key, int val) {
    char buf[32]; snprintf(buf, sizeof(buf), "%d", val);
    WritePrivateProfileStringA("emu1000", key, buf, ini_path);
}
static void save_config(void) {
    cfg_set("ip1000", m.exp_ip1000);
    cfg_set("em1000", m.exp_em1000);
    cfg_set("pl48", m.exp_pl48);
    cfg_set("joystick", cfg_joy);
    cfg_set("audio", cfg_audio);
    cfg_set("volume", cfg_volume);
    cfg_set("ps2_feed", cfg_ps2_feed);
    cfg_set("ps2_only", cfg_ps2_only);
    cfg_set("serial", cfg_serial);
    cfg_set("print_file", cfg_print_file);
}
static void load_config(void) {
    m.exp_ip1000 = cfg_get("ip1000", 1);
    m.exp_em1000 = cfg_get("em1000", 0);
    m.exp_pl48 = cfg_get("pl48", 0);
    cfg_joy = cfg_get("joystick", 1);
    cfg_audio = cfg_get("audio", 1);
    cfg_volume = cfg_get("volume", 70);
    cfg_ps2_feed = cfg_get("ps2_feed", 1);
    cfg_ps2_only = cfg_get("ps2_only", 0);
    cfg_serial = cfg_get("serial", 0);
    cfg_print_file = cfg_get("print_file", 0);
    m.joy_enabled = cfg_joy;
}

/* ---------- impressora ---------- */
static void print_flush(void) {
    if (m.print_len <= 0) return;
    if (cfg_print_file) {
        char path[MAX_PATH]; path_join(path, "impressora.txt");
        FILE *f = fopen(path, "ab");
        if (f) { fwrite(m.print_buf, 1, m.print_len, f); fclose(f); }
    } else {
        char printer[256]; DWORD sz = sizeof(printer);
        HANDLE hp = NULL;
        if (GetDefaultPrinterA(printer, &sz) && OpenPrinterA(printer, &hp, NULL)) {
            DOC_INFO_1A doc; memset(&doc, 0, sizeof(doc));
            doc.pDocName = "EMU1000";
            doc.pDatatype = "RAW";
            if (StartDocPrinterA(hp, 1, (LPBYTE)&doc)) {
                DWORD written = 0;
                StartPagePrinter(hp);
                WritePrinter(hp, m.print_buf, m.print_len, &written);
                EndPagePrinter(hp);
                EndDocPrinter(hp);
            }
            ClosePrinter(hp);
        } else {
            /* sem impressora padrao: guarda em arquivo */
            char path[MAX_PATH]; path_join(path, "impressora.txt");
            FILE *f = fopen(path, "ab");
            if (f) { fwrite(m.print_buf, 1, m.print_len, f); fclose(f); }
        }
    }
    m.print_len = 0;
    print_last_len = 0;
}
static void print_poll(void) {
    DWORD now = GetTickCount();
    if (m.print_len != print_last_len) {
        print_last_len = m.print_len;
        print_last_change = now;
        int i;
        for (i = 0; i < m.print_len; i++)
            if (m.print_buf[i] == 12) { print_flush(); return; }
    }
    if (m.print_len > 0 && now - print_last_change > 3000)
        print_flush();
}

/* ---------- serial ---------- */
static void serial_close(void) {
    if (serial_h != INVALID_HANDLE_VALUE) {
        CloseHandle(serial_h);
        serial_h = INVALID_HANDLE_VALUE;
    }
    serial_baud_applied = 0; serial_lcr_applied = -1;
}
static void serial_configure(void) {
    if (serial_h == INVALID_HANDLE_VALUE) return;
    DCB dcb; memset(&dcb, 0, sizeof(dcb));
    dcb.DCBlength = sizeof(dcb);
    if (!GetCommState(serial_h, &dcb)) return;
    dcb.BaudRate = machine_serial_baud(&m);
    int lcr = m.uart_lcr;
    dcb.ByteSize = (BYTE)(5 + (lcr & 3));
    dcb.StopBits = (lcr & 4) ? TWOSTOPBITS : ONESTOPBIT;
    dcb.Parity = (lcr & 8) ? ((lcr & 16) ? EVENPARITY : ODDPARITY) : NOPARITY;
    dcb.fBinary = TRUE;
    dcb.fDtrControl = DTR_CONTROL_ENABLE;
    dcb.fRtsControl = RTS_CONTROL_ENABLE;
    SetCommState(serial_h, &dcb);
    COMMTIMEOUTS to; memset(&to, 0, sizeof(to));
    to.ReadIntervalTimeout = MAXDWORD;
    SetCommTimeouts(serial_h, &to);
    serial_baud_applied = dcb.BaudRate;
    serial_lcr_applied = lcr;
}
static void serial_open(void) {
    serial_close();
    if (cfg_serial < 2) return;
    char name[32];
    snprintf(name, sizeof(name), "\\\\.\\COM%d", cfg_serial - 1);
    serial_h = CreateFileA(name, GENERIC_READ | GENERIC_WRITE, 0, NULL,
                           OPEN_EXISTING, 0, NULL);
    if (serial_h != INVALID_HANDLE_VALUE) serial_configure();
}
static void serial_poll(void) {
    uint8_t buf[512];
    int n = machine_serial_tx(&m, buf, sizeof(buf));
    if (n > 0) {
        if (cfg_serial == 1) {
            machine_serial_rx(&m, buf, n); /* loopback */
        } else if (serial_h != INVALID_HANDLE_VALUE) {
            DWORD written = 0;
            WriteFile(serial_h, buf, n, &written, NULL);
        }
    }
    if (serial_h != INVALID_HANDLE_VALUE) {
        DWORD got = 0;
        if (ReadFile(serial_h, buf, sizeof(buf), &got, NULL) && got > 0)
            machine_serial_rx(&m, buf, (int)got);
        DWORD msr = 0;
        if (GetCommModemStatus(serial_h, &msr)) {
            int v = 0;
            if (msr & MS_CTS_ON) v |= 0x10;
            if (msr & MS_DSR_ON) v |= 0x20;
            if (msr & MS_RING_ON) v |= 0x40;
            if (msr & MS_RLSD_ON) v |= 0x80;
            m.serial_msr = v | 0x0F;
        }
        if (machine_serial_baud(&m) != serial_baud_applied ||
            m.uart_lcr != serial_lcr_applied)
            serial_configure();
    }
}

/* ---------- audio ---------- */
static void audio_init(void) {
    WAVEFORMATEX fmt; memset(&fmt, 0, sizeof(fmt));
    fmt.wFormatTag = WAVE_FORMAT_PCM;
    fmt.nChannels = 1;
    fmt.nSamplesPerSec = 44100;
    fmt.wBitsPerSample = 16;
    fmt.nBlockAlign = 2;
    fmt.nAvgBytesPerSec = 88200;
    if (waveOutOpen(&wave_out, WAVE_MAPPER, &fmt, 0, 0, CALLBACK_NULL)
            != MMSYSERR_NOERROR) {
        wave_out = NULL;
        return;
    }
    int i;
    for (i = 0; i < ABUF_N; i++) {
        memset(&abuf_hdr[i], 0, sizeof(WAVEHDR));
        abuf_hdr[i].lpData = (LPSTR)abuf_data[i];
        abuf_hdr[i].dwBufferLength = ABUF_SAMPLES * 2;
        abuf_hdr[i].dwFlags = WHDR_DONE;
    }
}
static void audio_poll(void) {
    int16_t tmp[ABUF_SAMPLES];
    int n = machine_audio(&m, tmp, ABUF_SAMPLES);
    if (!wave_out || !cfg_audio) return;
    int i;
    for (i = 0; i < ABUF_N; i++) {
        if (!(abuf_hdr[i].dwFlags & WHDR_DONE)) continue;
        int got = (i == 0) ? n : machine_audio(&m, tmp, ABUF_SAMPLES);
        if (got <= 0) return;
        int j;
        for (j = 0; j < got; j++)
            abuf_data[i][j] = (int16_t)(tmp[j] * cfg_volume / 100);
        if (abuf_hdr[i].dwFlags & WHDR_PREPARED)
            waveOutUnprepareHeader(wave_out, &abuf_hdr[i], sizeof(WAVEHDR));
        abuf_hdr[i].dwBufferLength = got * 2;
        abuf_hdr[i].dwFlags = 0;
        waveOutPrepareHeader(wave_out, &abuf_hdr[i], sizeof(WAVEHDR));
        waveOutWrite(wave_out, &abuf_hdr[i], sizeof(WAVEHDR));
        n = 0;
    }
}

/* ---------- joystick ---------- */
static void joystick_poll(void) {
    m.joy1 = 0; m.joy2 = 0;
    if (!cfg_joy) return;
    JOYINFOEX ji; memset(&ji, 0, sizeof(ji));
    ji.dwSize = sizeof(ji);
    ji.dwFlags = JOY_RETURNALL;
    int id;
    for (id = 0; id < 2; id++) {
        if (joyGetPosEx(id, &ji) != JOYERR_NOERROR) continue;
        uint8_t v = 0;
        if (ji.dwYpos < 16384) v |= 1;
        if (ji.dwYpos > 49152) v |= 2;
        if (ji.dwXpos < 16384) v |= 4;
        if (ji.dwXpos > 49152) v |= 8;
        if (ji.dwButtons) v |= 16;
        if (ji.dwFlags & JOY_RETURNPOV) {
            DWORD pov = ji.dwPOV;
            if (pov != JOY_POVCENTERED) {
                if (pov >= 31500 || pov <= 4500) v |= 1;
                if (pov >= 13500 && pov <= 22500) v |= 2;
                if (pov >= 22500 && pov <= 31500) v |= 4;
                if (pov >= 4500 && pov <= 13500) v |= 8;
            }
        }
        if (id == 0) m.joy1 = v; else m.joy2 = v;
    }
    /* setas do teclado tambem acionam o joystick 1 */
    if (GetAsyncKeyState(VK_UP) & 0x8000) m.joy1 |= 1;
    if (GetAsyncKeyState(VK_DOWN) & 0x8000) m.joy1 |= 2;
    if (GetAsyncKeyState(VK_LEFT) & 0x8000) m.joy1 |= 4;
    if (GetAsyncKeyState(VK_RIGHT) & 0x8000) m.joy1 |= 8;
    if (GetAsyncKeyState(VK_RCONTROL) & 0x8000) m.joy1 |= 16;
}

/* ---------- teclado PS/2 (conjunto 2) ---------- */
static int ps2_code(int vk) {
    if (vk >= 'A' && vk <= 'Z') {
        static const uint8_t codes[26] = {
            0x1C,0x32,0x21,0x23,0x24,0x2B,0x34,0x33,0x43,0x3B,0x42,0x4B,0x3A,
            0x31,0x44,0x4D,0x15,0x2D,0x1B,0x2C,0x3C,0x2A,0x1D,0x22,0x35,0x1A
        };
        return codes[vk - 'A'];
    }
    if (vk >= '0' && vk <= '9') {
        static const uint8_t codes[10] = {
            0x45,0x16,0x1E,0x26,0x25,0x2E,0x36,0x3D,0x3E,0x46
        };
        return codes[vk - '0'];
    }
    switch (vk) {
    case VK_RETURN: return 0x5A;
    case VK_SPACE: return 0x29;
    case VK_BACK: return 0x66;
    case VK_SHIFT: case VK_LSHIFT: return 0x12;
    case VK_RSHIFT: return 0x59;
    case VK_CONTROL: case VK_LCONTROL: return 0x14;
    case VK_MENU: return 0x11;
    case VK_ESCAPE: return 0x76;
    case VK_TAB: return 0x0D;
    case VK_CAPITAL: return 0x58;
    case VK_OEM_1: return 0x4C;  /* ; */
    case VK_OEM_2: return 0x4A;  /* / */
    case VK_OEM_3: return 0x0E;  /* ` */
    case VK_OEM_4: return 0x54;  /* [ */
    case VK_OEM_5: return 0x5D;  /* \ */
    case VK_OEM_6: return 0x5B;  /* ] */
    case VK_OEM_7: return 0x52;  /* ' */
    case VK_OEM_COMMA: return 0x41;
    case VK_OEM_PERIOD: return 0x49;
    case VK_OEM_MINUS: return 0x4E;
    case VK_OEM_PLUS: return 0x55;
    default: return 0;
    }
}
static void ps2_key(int vk, int down) {
    if (!cfg_ps2_feed || !m.exp_pl48) return;
    int code = ps2_code(vk);
    if (!code) return;
    if (!down) machine_ps2_feed(&m, 0xF0);
    machine_ps2_feed(&m, (uint8_t)code);
}

/* ---------- teclado matriz ---------- */
static int vk_char(int vk, int shift) {
    if (vk >= 'A' && vk <= 'Z') return vk;
    if (vk >= '0' && vk <= '9') {
        if (!shift) return vk;
        return ")!@#$%^&*("[vk - '0'];
    }
    switch (vk) {
    case VK_RETURN: return '\r';
    case VK_SPACE: return ' ';
    case VK_BACK: return 0x7F;
    case VK_OEM_1: return shift ? ':' : ';';
    case VK_OEM_2: return shift ? '?' : '/';
    case VK_OEM_3: return shift ? '~' : '`';
    case VK_OEM_4: return shift ? '{' : '[';
    case VK_OEM_5: return shift ? '|' : '\\';
    case VK_OEM_6: return shift ? '}' : ']';
    case VK_OEM_7: return shift ? '"' : '\'';
    case VK_OEM_COMMA: return shift ? '<' : ',';
    case VK_OEM_PERIOD: return shift ? '>' : '.';
    case VK_OEM_MINUS: return shift ? '_' : '-';
    case VK_OEM_PLUS: return shift ? '+' : '=';
    default: return 0;
    }
}
static void matrix_key(int vk, int down) {
    if (cfg_ps2_only && m.exp_pl48) return;
    int shift = (GetKeyState(VK_SHIFT) & 0x8000) != 0;
    if (vk == VK_SHIFT || vk == VK_LSHIFT || vk == VK_RSHIFT) {
        m.key_shift = down;
        return;
    }
    if (vk == VK_CONTROL || vk == VK_LCONTROL || vk == VK_RCONTROL) {
        m.key_ctrl = down;
        return;
    }
    int ch = vk_char(vk, shift);
    if (!ch) return;
    if (!down) {
        /* solta nas duas formas (com e sem shift) */
        int ch2 = vk_char(vk, 0), ch3 = vk_char(vk, 1);
        if (ch2) machine_type_char(&m, ch2, 0);
        if (ch3 && ch3 != ch2) machine_type_char(&m, ch3, 0);
        m.key_shift = shift;
        return;
    }
    machine_type_char(&m, ch, 1);
    if (shift && ch >= 'A' && ch <= 'Z') m.key_shift = 1;
}

/* ---------- fita ---------- */
static void tape_insert_dialog(void) {
    char file[MAX_PATH] = "";
    char dir[MAX_PATH]; path_join(dir, "fitas");
    OPENFILENAMEA ofn; memset(&ofn, 0, sizeof(ofn));
    ofn.lStructSize = sizeof(ofn);
    ofn.hwndOwner = hwnd;
    ofn.lpstrFilter = "Fitas WAV\0*.wav\0Todos\0*.*\0";
    ofn.lpstrFile = file;
    ofn.nMaxFile = sizeof(file);
    ofn.lpstrInitialDir = dir;
    ofn.Flags = OFN_FILEMUSTEXIST | OFN_PATHMUSTEXIST;
    if (GetOpenFileNameA(&ofn)) machine_tape_insert(&m, file);
}
static void tape_record_dialog(void) {
    char file[MAX_PATH] = "nova-fita.wav";
    char dir[MAX_PATH]; path_join(dir, "fitas");
    OPENFILENAMEA ofn; memset(&ofn, 0, sizeof(ofn));
    ofn.lStructSize = sizeof(ofn);
    ofn.hwndOwner = hwnd;
    ofn.lpstrFilter = "Fitas WAV\0*.wav\0Todos\0*.*\0";
    ofn.lpstrFile = file;
    ofn.nMaxFile = sizeof(file);
    ofn.lpstrInitialDir = dir;
    ofn.lpstrDefExt = "wav";
    ofn.Flags = OFN_OVERWRITEPROMPT | OFN_PATHMUSTEXIST;
    if (GetSaveFileNameA(&ofn)) machine_tape_record(&m, file);
}

/* ---------- menus ---------- */
static void update_menu_checks(void) {
    HMENU menu = GetMenu(hwnd);
    if (!menu) return;
    CheckMenuItem(menu, ID_EXP_IP1000,
                  MF_BYCOMMAND | (m.exp_ip1000 ? MF_CHECKED : MF_UNCHECKED));
    CheckMenuItem(menu, ID_EXP_EM1000,
                  MF_BYCOMMAND | (m.exp_em1000 ? MF_CHECKED : MF_UNCHECKED));
    CheckMenuItem(menu, ID_EXP_PL48,
                  MF_BYCOMMAND | (m.exp_pl48 ? MF_CHECKED : MF_UNCHECKED));
    CheckMenuItem(menu, ID_JOY_ON,
                  MF_BYCOMMAND | (cfg_joy ? MF_CHECKED : MF_UNCHECKED));
    CheckMenuItem(menu, ID_AUDIO_ON,
                  MF_BYCOMMAND | (cfg_audio ? MF_CHECKED : MF_UNCHECKED));
    CheckMenuItem(menu, ID_PS2_FEED,
                  MF_BYCOMMAND | (cfg_ps2_feed ? MF_CHECKED : MF_UNCHECKED));
    CheckMenuItem(menu, ID_PS2_ONLY,
                  MF_BYCOMMAND | (cfg_ps2_only ? MF_CHECKED : MF_UNCHECKED));
    CheckMenuItem(menu, ID_PRINT_FILE,
                  MF_BYCOMMAND | (cfg_print_file ? MF_CHECKED : MF_UNCHECKED));
    int i;
    for (i = 0; i < 18; i++)
        CheckMenuItem(menu, ID_SERIAL_BASE + i,
                      MF_BYCOMMAND | (cfg_serial == i ? MF_CHECKED : MF_UNCHECKED));
}
static HMENU build_menu(void) {
    HMENU menu = CreateMenu();
    HMENU sub = CreatePopupMenu();
    AppendMenuA(sub, MF_STRING, ID_RESET_COLD, "Reset frio\tF2");
    AppendMenuA(sub, MF_STRING, ID_RESET_WARM, "Reset quente (EXIT)\tF3");
    AppendMenuA(sub, MF_SEPARATOR, 0, NULL);
    AppendMenuA(sub, MF_STRING, ID_EXIT, "Sair");
    AppendMenuA(menu, MF_POPUP, (UINT_PTR)sub, "Maquina");

    sub = CreatePopupMenu();
    AppendMenuA(sub, MF_STRING, ID_EXP_IP1000, "IP1000 (impressora)");
    AppendMenuA(sub, MF_STRING, ID_EXP_EM1000, "EM1000 (64 KiB)");
    AppendMenuA(sub, MF_STRING, ID_EXP_PL48, "PL48 (ROM B, 48 KiB, SD/PS2/RS/Centronics)");
    AppendMenuA(menu, MF_POPUP, (UINT_PTR)sub, "Expansoes");

    sub = CreatePopupMenu();
    AppendMenuA(sub, MF_STRING, ID_TAPE_INSERT, "Inserir fita WAV...\tF10");
    AppendMenuA(sub, MF_STRING, ID_TAPE_EJECT, "Ejetar fita");
    AppendMenuA(sub, MF_SEPARATOR, 0, NULL);
    AppendMenuA(sub, MF_STRING, ID_TAPE_PLAY, "Play\tF5");
    AppendMenuA(sub, MF_STRING, ID_TAPE_RECORD, "Gravar em WAV novo...\tF7");
    AppendMenuA(sub, MF_STRING, ID_TAPE_STOP, "Parar\tF6");
    AppendMenuA(sub, MF_STRING, ID_TAPE_REW, "Rebobinar\tF8");
    AppendMenuA(sub, MF_STRING, ID_TAPE_FF, "Avancar\tF9");
    AppendMenuA(menu, MF_POPUP, (UINT_PTR)sub, "Fita");

    sub = CreatePopupMenu();
    AppendMenuA(sub, MF_STRING, ID_JOY_ON, "Joystick do Windows ligado");
    AppendMenuA(sub, MF_SEPARATOR, 0, NULL);
    AppendMenuA(sub, MF_STRING, ID_PS2_FEED, "Teclado USB alimenta PS/2 (PL48)");
    AppendMenuA(sub, MF_STRING, ID_PS2_ONLY, "Teclado somente PS/2 (nao matriz)");
    AppendMenuA(menu, MF_POPUP, (UINT_PTR)sub, "Teclado/Joystick");

    sub = CreatePopupMenu();
    AppendMenuA(sub, MF_STRING, ID_AUDIO_ON, "Som ligado");
    AppendMenuA(sub, MF_STRING, ID_VOL_UP, "Volume +");
    AppendMenuA(sub, MF_STRING, ID_VOL_DOWN, "Volume -");
    AppendMenuA(menu, MF_POPUP, (UINT_PTR)sub, "Som");

    sub = CreatePopupMenu();
    AppendMenuA(sub, MF_STRING, ID_SERIAL_BASE + 0, "Nenhuma");
    AppendMenuA(sub, MF_STRING, ID_SERIAL_BASE + 1, "Loopback (teste)");
    int i;
    for (i = 1; i <= 16; i++) {
        char label[16]; snprintf(label, sizeof(label), "COM%d", i);
        AppendMenuA(sub, MF_STRING, ID_SERIAL_BASE + 1 + i, label);
    }
    AppendMenuA(menu, MF_POPUP, (UINT_PTR)sub, "Serial RS-232");

    sub = CreatePopupMenu();
    AppendMenuA(sub, MF_STRING, ID_PRINT_FLUSH, "Enviar agora p/ impressora");
    AppendMenuA(sub, MF_STRING, ID_PRINT_FILE, "Imprimir em impressora.txt");
    AppendMenuA(menu, MF_POPUP, (UINT_PTR)sub, "Impressora");

    sub = CreatePopupMenu();
    AppendMenuA(sub, MF_STRING, ID_ABOUT, "Sobre o EMU1000\tF1");
    AppendMenuA(menu, MF_POPUP, (UINT_PTR)sub, "Ajuda");
    return menu;
}

/* ---------- desenho ---------- */
static const char *tape_state_name(int s) {
    switch (s) {
    case 1: return "PLAY";
    case 2: return "GRAVANDO";
    case 3: return "AVANCANDO";
    case 4: return "REBOBINANDO";
    default: return "PARADA";
    }
}
static void paint(HWND h) {
    PAINTSTRUCT ps;
    HDC dc = BeginPaint(h, &ps);
    RECT rc; GetClientRect(h, &rc);
    int status_h = 64;
    int vw = rc.right, vh = rc.bottom - status_h;
    if (GetTickCount() < splash_until) {
        HBRUSH bg = CreateSolidBrush(RGB(0, 64, 0));
        FillRect(dc, &rc, bg);
        DeleteObject(bg);
        SetBkMode(dc, TRANSPARENT);
        SetTextColor(dc, RGB(0, 255, 0));
        HFONT font = CreateFontA(42, 0, 0, 0, FW_BOLD, 0, 0, 0,
                                 DEFAULT_CHARSET, 0, 0, 0, 0, "Consolas");
        HFONT old = SelectObject(dc, font);
        RECT tr = rc; tr.top = rc.bottom / 2 - 110;
        DrawTextA(dc, "EMU1000", -1, &tr, DT_CENTER);
        SelectObject(dc, old); DeleteObject(font);
        font = CreateFontA(24, 0, 0, 0, FW_NORMAL, 0, 0, 0,
                           DEFAULT_CHARSET, 0, 0, 0, 0, "Consolas");
        old = SelectObject(dc, font);
        tr.top = rc.bottom / 2 - 40;
        DrawTextA(dc, "Simulador do CCE MC-1000", -1, &tr, DT_CENTER);
        tr.top = rc.bottom / 2;
        DrawTextA(dc, EMU_AUTHOR, -1, &tr, DT_CENTER);
        tr.top = rc.bottom / 2 + 40;
        DrawTextA(dc, "Versao " EMU_VERSION, -1, &tr, DT_CENTER);
        SelectObject(dc, old); DeleteObject(font);
        EndPaint(h, &ps);
        return;
    }
    machine_render(&m);
    static uint32_t dib_bits[MC_FB_W * MC_FB_H];
    int i;
    for (i = 0; i < MC_FB_W * MC_FB_H; i++) {
        uint32_t c = m.fb[i];
        dib_bits[i] = ((c & 0xFF0000) >> 16) | (c & 0x00FF00) |
                      ((c & 0x0000FF) << 16);
    }
    BITMAPINFO bmi; memset(&bmi, 0, sizeof(bmi));
    bmi.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
    bmi.bmiHeader.biWidth = MC_FB_W;
    bmi.bmiHeader.biHeight = -MC_FB_H;
    bmi.bmiHeader.biPlanes = 1;
    bmi.bmiHeader.biBitCount = 32;
    bmi.bmiHeader.biCompression = BI_RGB;
    int dw = vw, dh = vw * 3 / 4;
    if (dh > vh) { dh = vh; dw = vh * 4 / 3; }
    int dx = (vw - dw) / 2;
    SetStretchBltMode(dc, COLORONCOLOR);
    StretchDIBits(dc, dx, 0, dw, dh, 0, 0, MC_FB_W, MC_FB_H,
                  dib_bits, &bmi, DIB_RGB_COLORS, SRCCOPY);
    /* barra de estado */
    RECT sr = rc; sr.top = rc.bottom - status_h;
    HBRUSH bg = CreateSolidBrush(GetSysColor(COLOR_BTNFACE));
    FillRect(dc, &sr, bg);
    DeleteObject(bg);
    SetBkMode(dc, TRANSPARENT);
    SetTextColor(dc, GetSysColor(COLOR_BTNTEXT));
    char line[512];
    const char *tape_name = m.tape_path[0] ? strrchr(m.tape_path, '\\') : NULL;
    tape_name = tape_name ? tape_name + 1 : (m.tape_path[0] ? m.tape_path : "(sem fita)");
    double pos = machine_tape_position(&m);
    double dur = machine_tape_seconds(&m);
    snprintf(line, sizeof(line),
             "%s%s%s | Fita: %s %s %02d:%02d/%02d:%02d | Serial: %s %d baud | "
             "Impressora: %d bytes | PS/2 LEDs: %02X | Som: %s %d%%",
             m.exp_pl48 ? "PL48 " : (m.exp_em1000 ? "EM1000 " : "16KiB "),
             m.exp_ip1000 ? "IP1000 " : "",
             cfg_joy ? "JOY" : "",
             tape_state_name(m.tape_state), tape_name,
             (int)pos / 60, (int)pos % 60, (int)dur / 60, (int)dur % 60,
             cfg_serial == 0 ? "nenhuma" : cfg_serial == 1 ? "loopback" : "COM",
             machine_serial_baud(&m), m.print_len, m.ps2_leds & 0xFF,
             cfg_audio ? "ligado" : "desligado", cfg_volume);
    RECT tr = sr; tr.top += 34; tr.left += 6;
    DrawTextA(dc, line, -1, &tr, DT_LEFT | DT_SINGLELINE);
    EndPaint(h, &ps);
}

static void command(int id) {
    switch (id) {
    case ID_RESET_COLD: machine_reset(&m); break;
    case ID_RESET_WARM: machine_warm_reset(&m); break;
    case ID_EXIT: PostQuitMessage(0); break;
    case ID_ABOUT:
        MessageBoxA(hwnd,
            "EMU1000 " EMU_VERSION "\nSimulador do CCE MC-1000\n"
            EMU_AUTHOR "\n\n"
            "Z80 a 3,579545 MHz, video MC6847, som AY-3-8910.\n"
            "Expansoes: IP1000, EM1000 e PL48 (SD, PS/2, RS-232, Centronics).\n"
            "Fita cassete em arquivo WAV na pasta fitas.\n"
            "Veja os manuais de instalacao e utilizacao.",
            "Sobre o EMU1000 " EMU_VERSION, MB_OK | MB_ICONINFORMATION);
        break;
    case ID_EXP_IP1000:
        m.exp_ip1000 = !m.exp_ip1000; machine_reset(&m); break;
    case ID_EXP_EM1000:
        m.exp_em1000 = !m.exp_em1000; machine_reset(&m); break;
    case ID_EXP_PL48:
        m.exp_pl48 = !m.exp_pl48; machine_reset(&m); break;
    case ID_JOY_ON:
        cfg_joy = !cfg_joy; m.joy_enabled = cfg_joy; break;
    case ID_AUDIO_ON: cfg_audio = !cfg_audio; break;
    case ID_VOL_UP:
        cfg_volume += 10; if (cfg_volume > 100) cfg_volume = 100; break;
    case ID_VOL_DOWN:
        cfg_volume -= 10; if (cfg_volume < 0) cfg_volume = 0; break;
    case ID_PS2_FEED: cfg_ps2_feed = !cfg_ps2_feed; break;
    case ID_PS2_ONLY: cfg_ps2_only = !cfg_ps2_only; break;
    case ID_TAPE_INSERT: case ID_BTN_INS: tape_insert_dialog(); break;
    case ID_TAPE_EJECT: case ID_BTN_EJ: machine_tape_eject(&m); break;
    case ID_TAPE_PLAY: case ID_BTN_PLAY: machine_tape_play(&m); break;
    case ID_TAPE_RECORD: case ID_BTN_REC: tape_record_dialog(); break;
    case ID_TAPE_STOP: case ID_BTN_STOP: machine_tape_stop(&m); break;
    case ID_TAPE_REW: case ID_BTN_REW: machine_tape_rewind(&m); break;
    case ID_TAPE_FF: case ID_BTN_FF: machine_tape_ff(&m); break;
    case ID_PRINT_FLUSH: print_flush(); break;
    case ID_PRINT_FILE: cfg_print_file = !cfg_print_file; break;
    default:
        if (id >= ID_SERIAL_BASE && id < ID_SERIAL_BASE + 18) {
            cfg_serial = id - ID_SERIAL_BASE;
            serial_open();
        }
        break;
    }
    save_config();
    update_menu_checks();
    SetFocus(hwnd);
}

static LRESULT CALLBACK wnd_proc(HWND h, UINT msg, WPARAM wp, LPARAM lp) {
    switch (msg) {
    case WM_CREATE: {
        const char *labels[] = {"Play", "Gravar", "Parar", "Rebobinar",
                                "Avancar", "Inserir", "Ejetar"};
        int ids[] = {ID_BTN_PLAY, ID_BTN_REC, ID_BTN_STOP, ID_BTN_REW,
                     ID_BTN_FF, ID_BTN_INS, ID_BTN_EJ};
        int i;
        for (i = 0; i < 7; i++)
            CreateWindowA("BUTTON", labels[i],
                          WS_CHILD | WS_VISIBLE | BS_PUSHBUTTON,
                          6 + i * 92, 0, 86, 26, h,
                          (HMENU)(UINT_PTR)ids[i], NULL, NULL);
        return 0;
    }
    case WM_SIZE: {
        int i;
        for (i = 0; i < 7; i++) {
            HWND btn = GetDlgItem(h, ID_BTN_PLAY + i);
            if (btn) SetWindowPos(btn, NULL, 6 + i * 92,
                                  HIWORD(lp) - 60, 86, 26,
                                  SWP_NOZORDER);
        }
        InvalidateRect(h, NULL, TRUE);
        return 0;
    }
    case WM_PAINT: paint(h); return 0;
    case WM_COMMAND: command(LOWORD(wp)); return 0;
    case WM_KEYDOWN:
    case WM_SYSKEYDOWN: {
        int vk = (int)wp;
        if (vk == VK_F1) { command(ID_ABOUT); return 0; }
        if (vk == VK_F2) { command(ID_RESET_COLD); return 0; }
        if (vk == VK_F3) { command(ID_RESET_WARM); return 0; }
        if (vk == VK_F5) { command(ID_TAPE_PLAY); return 0; }
        if (vk == VK_F6) { command(ID_TAPE_STOP); return 0; }
        if (vk == VK_F7) { command(ID_TAPE_RECORD); return 0; }
        if (vk == VK_F8) { command(ID_TAPE_REW); return 0; }
        if (vk == VK_F9) { command(ID_TAPE_FF); return 0; }
        if (vk == VK_F10) { command(ID_TAPE_INSERT); return 0; }
        if (!(lp & 0x40000000)) { /* sem auto-repeat */
            matrix_key(vk, 1);
            ps2_key(vk, 1);
        }
        return 0;
    }
    case WM_KEYUP:
    case WM_SYSKEYUP:
        matrix_key((int)wp, 0);
        ps2_key((int)wp, 0);
        return 0;
    case WM_DESTROY:
        save_config();
        print_flush();
        serial_close();
        if (wave_out) waveOutClose(wave_out);
        PostQuitMessage(0);
        return 0;
    }
    return DefWindowProcA(h, msg, wp, lp);
}

int WINAPI WinMain(HINSTANCE inst, HINSTANCE prev, LPSTR cmd, int show) {
    (void)prev; (void)cmd;
    GetModuleFileNameA(NULL, base_dir, MAX_PATH);
    char *slash = strrchr(base_dir, '\\');
    if (slash) *slash = 0;
    path_join(ini_path, "emu1000.ini");

    machine_init(&m);
    load_config();
    char dir[MAX_PATH];
    path_join(dir, "rom-a");
    int rom_a = machine_load_rom_a(&m, dir);
    path_join(dir, "rom-b");
    int rom_b = machine_load_rom_b(&m, dir);
    path_join(dir, "sd");
    CreateDirectoryA(dir, NULL);
    machine_set_sd_folder(&m, dir);
    path_join(dir, "fitas");
    CreateDirectoryA(dir, NULL);
    if (!rom_a || !rom_b) {
        char msg[512];
        snprintf(msg, sizeof(msg),
                 "ROM nao encontrada (%s%s).\n"
                 "Mantenha as pastas rom-a e rom-b ao lado do emu1000.exe.",
                 rom_a ? "" : "rom-a ", rom_b ? "" : "rom-b");
        MessageBoxA(NULL, msg, "EMU1000 " EMU_VERSION, MB_OK | MB_ICONERROR);
        if (!rom_a && !m.exp_pl48) return 1;
        if (!rom_b && m.exp_pl48) m.exp_pl48 = 0;
    }
    machine_reset(&m);
    serial_open();
    audio_init();
    splash_until = GetTickCount() + 1800;

    WNDCLASSA wc; memset(&wc, 0, sizeof(wc));
    wc.lpfnWndProc = wnd_proc;
    wc.hInstance = inst;
    wc.hCursor = LoadCursor(NULL, IDC_ARROW);
    wc.hbrBackground = (HBRUSH)(COLOR_BTNFACE + 1);
    wc.lpszClassName = "EMU1000Window";
    RegisterClassA(&wc);
    hwnd = CreateWindowA("EMU1000Window",
                         "EMU1000 " EMU_VERSION " - " EMU_AUTHOR,
                         WS_OVERLAPPEDWINDOW,
                         CW_USEDEFAULT, CW_USEDEFAULT, 800, 700,
                         NULL, build_menu(), inst, NULL);
    update_menu_checks();
    ShowWindow(hwnd, show);
    UpdateWindow(hwnd);
    SetFocus(hwnd);

    LARGE_INTEGER freq, last, now;
    QueryPerformanceFrequency(&freq);
    QueryPerformanceCounter(&last);
    double cycle_acc = 0;
    MSG msg;
    int running = 1;
    while (running) {
        while (PeekMessageA(&msg, NULL, 0, 0, PM_REMOVE)) {
            if (msg.message == WM_QUIT) running = 0;
            TranslateMessage(&msg);
            DispatchMessageA(&msg);
        }
        if (!running) break;
        QueryPerformanceCounter(&now);
        double elapsed = (double)(now.QuadPart - last.QuadPart) / freq.QuadPart;
        last = now;
        if (elapsed > 0.1) elapsed = 0.1;
        if (GetTickCount() >= splash_until) {
            /* velocidade fiel: 3.579545 MHz, sem aceleracao */
            cycle_acc += elapsed * MC_CPU_HZ;
            int cycles = (int)cycle_acc;
            cycle_acc -= cycles;
            if (cycles > 0) machine_run(&m, cycles);
            joystick_poll();
            serial_poll();
            print_poll();
            audio_poll();
        }
        InvalidateRect(hwnd, NULL, FALSE);
        Sleep(8);
    }
    return 0;
}
