/*
 * ch376.c - Simulador CH376 (C99, so libc; Windows mingw e Linux).
 *
 * Porte fiel de ch376_sim.py: mesmos comandos, codigos de status e
 * semantica de cwd/enumeracao. Diferenca: os arquivos sao reais,
 * na pasta indicada em ch376_init (ler/gravar/apagar/criar
 * diretorio/enumerar direto no host). Busca de nomes e
 * case-insensitive (arquivo "teste.txt" no host aparece e abre
 * como "TESTE.TXT"); arquivos criados nascem maiusculos.
 *
 * Comandos: CHECK_EXIST, SET_USB_MODE, DISK_MOUNT, SET_FILE_NAME,
 * FILE_OPEN (arquivo, diretorio e enumeracao com '*'),
 * FILE_ENUM_GO, FILE_CREATE, DIR_CREATE, FILE_CLOSE,
 * GET_FILE_SIZE, BYTE_READ/RD_GO, BYTE_WRITE/WR_GO, RD_USB_DATA0,
 * WR_REQ_DATA, BYTE_LOCATE, GET_STATUS, DISK_CAPACITY/QUERY,
 * FILE_ERASE. Nao simula tempos/busy, USB, setores nem LFN.
 */
#ifndef _WIN32
#define _POSIX_C_SOURCE 200809L
#endif

#include "ch376.h"

#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/types.h>

#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#else
#include <dirent.h>
#include <unistd.h>
#endif

#define CH376_MAGIC 0x43483736UL /* "CH76" */

/* Status (datasheet CH376DS1), iguais aos do modelo Python. */
#define ST_SUCCESS   0x14 /* USB_INT_SUCCESS */
#define ST_DISK_READ 0x1D /* USB_INT_DISK_READ */
#define ST_DISK_WRITE 0x1E /* USB_INT_DISK_WRITE */
#define ST_DISK_ERR  0x1F /* USB_INT_DISK_ERR */
#define ST_OPEN_DIR  0x41 /* ERR_OPEN_DIR */
#define ST_MISS_FILE 0x42 /* ERR_MISS_FILE */
#define ST_FOUND_NAME 0x43 /* ERR_FOUND_NAME */
#define ST_DISCON    0x82 /* ERR_DISK_DISCON */

/* ---------------------------------------------------------------- */
/* Utilidades de string/caminho                                     */
/* ---------------------------------------------------------------- */

static char ascii_upper(char ch)
{
    if (ch >= 'a' && ch <= 'z')
        return (char)(ch - 'a' + 'A');
    return ch;
}

static void upper_copy(char *dst, const char *src, size_t dstsz)
{
    size_t i = 0;
    if (dstsz == 0)
        return;
    while (src[i] != '\0' && i + 1 < dstsz) {
        dst[i] = ascii_upper(src[i]);
        i++;
    }
    dst[i] = '\0';
}

static int ascii_iequal(const char *a, const char *b)
{
    while (*a != '\0' && *b != '\0') {
        if (ascii_upper(*a) != ascii_upper(*b))
            return 0;
        a++;
        b++;
    }
    return *a == *b;
}

static void copy_str(char *dst, const char *src, size_t dstsz)
{
    size_t i = 0;
    if (dstsz == 0)
        return;
    while (src[i] != '\0' && i + 1 < dstsz) {
        dst[i] = src[i];
        i++;
    }
    dst[i] = '\0';
}

/* Junta base + '/' + nome (sem duplicar a barra). 0 se nao couber. */
static int join_path(char *dst, size_t dstsz, const char *base,
                     const char *name)
{
    size_t bl = strlen(base);
    size_t nl = strlen(name);
    int sep = (bl > 0 && base[bl - 1] != '/' && base[bl - 1] != '\\');
    if (bl + (size_t)sep + nl + 1 > dstsz)
        return 0;
    memcpy(dst, base, bl);
    if (sep)
        dst[bl++] = '/';
    memcpy(dst + bl, name, nl + 1);
    return 1;
}

/* ---------------------------------------------------------------- */
/* Camada de filesystem do host (Windows / POSIX)                   */
/* ---------------------------------------------------------------- */

/* 1 se existe; preenche *is_dir e *size (quando nao NULL). */
static int host_stat(const char *path, int *is_dir, unsigned long *size)
{
#ifdef _WIN32
    DWORD attr = GetFileAttributesA(path);
    struct stat st;
    if (attr == INVALID_FILE_ATTRIBUTES)
        return 0;
    if (is_dir != NULL)
        *is_dir = (attr & FILE_ATTRIBUTE_DIRECTORY) != 0;
    if (size != NULL) {
        *size = 0;
        if (stat(path, &st) == 0 && st.st_size > 0)
            *size = (unsigned long)st.st_size;
    }
    return 1;
#else
    struct stat st;
    if (stat(path, &st) != 0)
        return 0;
    if (is_dir != NULL)
        *is_dir = S_ISDIR(st.st_mode);
    if (size != NULL)
        *size = st.st_size > 0 ? (unsigned long)st.st_size : 0;
    return 1;
#endif
}

static int host_mkdir_one(const char *path)
{
#ifdef _WIN32
    return CreateDirectoryA(path, NULL) != 0;
#else
    return mkdir(path, 0777) == 0;
#endif
}

static int host_delete_file(const char *path)
{
#ifdef _WIN32
    return DeleteFileA(path) != 0;
#else
    return unlink(path) == 0;
#endif
}

static int host_rmdir(const char *path)
{
#ifdef _WIN32
    return RemoveDirectoryA(path) != 0;
#else
    return rmdir(path) == 0;
#endif
}

/* mkdir -p: cria todos os componentes que faltarem.
 * Retorna 1 se o caminho final e um diretorio. */
static int mkdir_p(const char *path)
{
    char buf[1024];
    size_t i, len;
    int is_dir = 0;

    if (path == NULL || path[0] == '\0')
        return 0;
    copy_str(buf, path, sizeof(buf));
    len = strlen(buf);
    /* Nao tentar criar a raiz ("/" ou "C:"). */
    i = 1;
    if (len >= 2 && buf[1] == ':')
        i = 2;
    for (; i < len; i++) {
        if (buf[i] == '/' || buf[i] == '\\') {
            buf[i] = '\0';
            if (buf[0] != '\0')
                host_mkdir_one(buf); /* ignora "ja existe" */
            buf[i] = '/';
        }
    }
    host_mkdir_one(buf);
    return host_stat(buf, &is_dir, NULL) && is_dir;
}

/* Garante o diretorio pai de um caminho de arquivo. */
static void ensure_parent(const char *hostpath)
{
    char buf[1024];
    char *slash;
    copy_str(buf, hostpath, sizeof(buf));
    slash = strrchr(buf, '/');
#ifdef _WIN32
    {
        char *bs = strrchr(buf, '\\');
        if (bs != NULL && (slash == NULL || bs > slash))
            slash = bs;
    }
#endif
    if (slash != NULL && slash != buf) {
        *slash = '\0';
        mkdir_p(buf);
    }
}

/* Lista um diretorio (sem "." e ".."). Aloca *out (free do
 * chamador). Retorna 1 se o diretorio pode ser lido. */
static int list_dir(const char *hostpath, CH376EnumItem **out, int *count)
{
    CH376EnumItem *items = NULL;
    int n = 0, cap = 0;

    *out = NULL;
    *count = 0;
#ifdef _WIN32
    {
        char pattern[1024];
        WIN32_FIND_DATAA fd;
        HANDLE h;
        if (!join_path(pattern, sizeof(pattern), hostpath, "*"))
            return 0;
        h = FindFirstFileA(pattern, &fd);
        if (h == INVALID_HANDLE_VALUE) {
            /* Diretorio vazio ou inexistente: distingue pelo stat. */
            int is_dir = 0;
            return host_stat(hostpath, &is_dir, NULL) && is_dir;
        }
        do {
            if (strcmp(fd.cFileName, ".") == 0 ||
                strcmp(fd.cFileName, "..") == 0)
                continue;
            if (n == cap) {
                CH376EnumItem *tmp;
                cap = cap ? cap * 2 : 16;
                tmp = (CH376EnumItem *)realloc(
                    items, (size_t)cap * sizeof(*items));
                if (tmp == NULL) {
                    free(items);
                    FindClose(h);
                    return 0;
                }
                items = tmp;
            }
            copy_str(items[n].name, fd.cFileName, sizeof(items[n].name));
            if (!join_path(items[n].host, sizeof(items[n].host),
                           hostpath, fd.cFileName))
                continue;
            items[n].is_dir =
                (fd.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) != 0;
            n++;
        } while (FindNextFileA(h, &fd));
        FindClose(h);
    }
#else
    {
        DIR *d = opendir(hostpath);
        struct dirent *de;
        if (d == NULL)
            return 0;
        while ((de = readdir(d)) != NULL) {
            int is_dir = 0;
            if (strcmp(de->d_name, ".") == 0 ||
                strcmp(de->d_name, "..") == 0)
                continue;
            if (n == cap) {
                CH376EnumItem *tmp;
                cap = cap ? cap * 2 : 16;
                tmp = (CH376EnumItem *)realloc(
                    items, (size_t)cap * sizeof(*items));
                if (tmp == NULL) {
                    free(items);
                    closedir(d);
                    return 0;
                }
                items = tmp;
            }
            copy_str(items[n].name, de->d_name, sizeof(items[n].name));
            if (!join_path(items[n].host, sizeof(items[n].host),
                           hostpath, de->d_name))
                continue;
            host_stat(items[n].host, &is_dir, NULL);
            items[n].is_dir = is_dir;
            n++;
        }
        closedir(d);
    }
#endif
    *out = items;
    *count = n;
    return 1;
}

/* Apaga um diretorio e todo o conteudo (FILE_ERASE em diretorio:
 * no Python a entrada some com sucesso; aqui some de verdade). */
static int delete_tree(const char *hostpath)
{
    CH376EnumItem *items = NULL;
    int n = 0, i, ok = 1;
    if (list_dir(hostpath, &items, &n)) {
        for (i = 0; i < n; i++) {
            if (items[i].is_dir) {
                if (!delete_tree(items[i].host))
                    ok = 0;
            } else if (!host_delete_file(items[i].host)) {
                ok = 0;
            }
        }
        free(items);
    }
    if (!host_rmdir(hostpath))
        ok = 0;
    return ok;
}

/* ---------------------------------------------------------------- */
/* Nomes logicos CH376 -> caminho no host                           */
/* ---------------------------------------------------------------- */

/* Valida caminho logico ja resolvido ("" = raiz): componentes nao
 * vazios, sem "."/".." (nao escapar da pasta do SD) e sem
 * caracteres invalidos em nome de arquivo no Windows. */
static int logical_valid(const char *logical)
{
    const char *p = logical;
    if (*p == '\0')
        return 1;
    for (;;) {
        const char *slash = strchr(p, '/');
        size_t len = slash ? (size_t)(slash - p) : strlen(p);
        size_t i;
        if (len == 0)
            return 0;
        if ((len == 1 && p[0] == '.') ||
            (len == 2 && p[0] == '.' && p[1] == '.'))
            return 0;
        for (i = 0; i < len; i++) {
            unsigned char ch = (unsigned char)p[i];
            if (ch < 0x20 || ch == 0x7F || ch == '\\' || ch == ':' ||
                ch == '*' || ch == '?' || ch == '"' || ch == '<' ||
                ch == '>' || ch == '|')
                return 0;
        }
        if (slash == NULL)
            return 1;
        p = slash + 1;
    }
}

/* Resolve nome do SET_FILE_NAME: '/' inicial = raiz, senao cwd.
 * Resultado maiusculo, sem barra inicial ("" = raiz). */
static int resolve_name(CH376 *c, const char *raw, char *out, size_t outsz)
{
    char upper[512];
    if (raw[0] == '/') {
        upper_copy(upper, raw + 1, sizeof(upper));
        copy_str(out, upper, outsz);
    } else {
        upper_copy(upper, raw, sizeof(upper));
        if (upper[0] == '\0')
            copy_str(out, c->cwd, outsz);
        else if (c->cwd[0] == '\0')
            copy_str(out, upper, outsz);
        else
            join_path(out, outsz, c->cwd, upper);
    }
    return logical_valid(out);
}

/* Caminho logico -> caminho no host, casando cada componente com
 * o nome real (case-insensitive) quando ele existe; componente
 * inexistente entra maiusculo (p/ criacao). */
static void logical_to_host(CH376 *c, const char *logical,
                            char *out, size_t outsz)
{
    char cur[1024];
    const char *p = logical;
    copy_str(cur, c->folder, sizeof(cur));
    while (*p != '\0') {
        const char *slash = strchr(p, '/');
        size_t len = slash ? (size_t)(slash - p) : strlen(p);
        char comp[256];
        char next[1024];
        CH376EnumItem *items = NULL;
        int n = 0, i, found = 0;
        if (len >= sizeof(comp))
            len = sizeof(comp) - 1;
        memcpy(comp, p, len);
        comp[len] = '\0';
        if (list_dir(cur, &items, &n)) {
            for (i = 0; i < n; i++) {
                if (ascii_iequal(items[i].name, comp)) {
                    copy_str(next, items[i].host, sizeof(next));
                    found = 1;
                    break;
                }
            }
            free(items);
        }
        if (!found)
            join_path(next, sizeof(next), cur, comp);
        copy_str(cur, next, sizeof(cur));
        if (slash == NULL)
            break;
        p = slash + 1;
    }
    copy_str(out, cur, outsz);
}

/* ---------------------------------------------------------------- */
/* Estado interno                                                   */
/* ---------------------------------------------------------------- */

static void close_open(CH376 *c)
{
    if (c->fp != NULL)
        fclose(c->fp);
    c->fp = NULL;
    c->has_open = 0;
    c->open_name[0] = '\0';
    c->open_host[0] = '\0';
    c->open_pos = 0;
}

static void set_queue(CH376 *c, const uint8_t *data, int len)
{
    if (len > (int)sizeof(c->read_queue))
        len = (int)sizeof(c->read_queue);
    memcpy(c->read_queue, data, (size_t)len);
    c->rq_len = len;
    c->rq_pos = 0;
}

static void queue_byte(CH376 *c, uint8_t val)
{
    set_queue(c, &val, 1);
}

static void queue_u32le(CH376 *c, unsigned long val)
{
    uint8_t b[4];
    b[0] = (uint8_t)(val & 0xFF);
    b[1] = (uint8_t)((val >> 8) & 0xFF);
    b[2] = (uint8_t)((val >> 16) & 0xFF);
    b[3] = (uint8_t)((val >> 24) & 0xFF);
    set_queue(c, b, 4);
}

static void set_pending_u32le(CH376 *c, unsigned long val)
{
    c->pending[0] = (uint8_t)(val & 0xFF);
    c->pending[1] = (uint8_t)((val >> 8) & 0xFF);
    c->pending[2] = (uint8_t)((val >> 16) & 0xFF);
    c->pending[3] = (uint8_t)((val >> 24) & 0xFF);
    c->pending_len = 4;
}

/* Tamanho do arquivo aberto (0 se nenhum). */
static unsigned long open_size(CH376 *c)
{
    unsigned long size = 0;
    if (!c->has_open || c->fp == NULL)
        return 0;
    fflush(c->fp);
    if (host_stat(c->open_host, NULL, &size))
        return size;
    if (fseek(c->fp, 0, SEEK_END) == 0) {
        long end = ftell(c->fp);
        if (end > 0)
            size = (unsigned long)end;
    }
    return size;
}

/* ---------------------------------------------------------------- */
/* Enumeracao                                                       */
/* ---------------------------------------------------------------- */

static void enum_clear(CH376 *c)
{
    free(c->enum_items);
    c->enum_items = NULL;
    c->enum_count = 0;
    c->enum_cap = 0;
    c->enum_idx = 0;
}

static void enum_push(CH376 *c, const char *name, const char *host,
                      int is_dir)
{
    if (c->enum_count == c->enum_cap) {
        CH376EnumItem *tmp;
        int cap = c->enum_cap ? c->enum_cap * 2 : 16;
        tmp = (CH376EnumItem *)realloc(c->enum_items,
                                       (size_t)cap * sizeof(*tmp));
        if (tmp == NULL)
            return;
        c->enum_items = tmp;
        c->enum_cap = cap;
    }
    copy_str(c->enum_items[c->enum_count].name, name,
             sizeof(c->enum_items[c->enum_count].name));
    copy_str(c->enum_items[c->enum_count].host, host,
             sizeof(c->enum_items[c->enum_count].host));
    c->enum_items[c->enum_count].is_dir = is_dir;
    c->enum_count++;
}

static int enum_cmp(const void *a, const void *b)
{
    return strcmp(((const CH376EnumItem *)a)->name,
                  ((const CH376EnumItem *)b)->name);
}

/* Registro de diretorio FAT de 32 bytes, igual ao _dir_record do
 * Python: nome 8 + extensao 3 (espacos), atributo $10/$20 em
 * [11], tamanho little-endian em [28..31] (0 p/ diretorio). */
static void dir_record(const CH376EnumItem *item, uint8_t rec[32])
{
    char base[64], ext[64];
    const char *dot;
    size_t bl, el;
    memset(rec, 0, 32);
    memset(rec, ' ', 11);
    if (strcmp(item->name, ".") == 0 || strcmp(item->name, "..") == 0) {
        copy_str(base, item->name, sizeof(base));
        ext[0] = '\0';
    } else if ((dot = strrchr(item->name, '.')) != NULL) {
        size_t n = (size_t)(dot - item->name);
        if (n >= sizeof(base))
            n = sizeof(base) - 1;
        memcpy(base, item->name, n);
        base[n] = '\0';
        copy_str(ext, dot + 1, sizeof(ext));
    } else {
        copy_str(base, item->name, sizeof(base));
        ext[0] = '\0';
    }
    bl = strlen(base);
    if (bl > 8)
        bl = 8;
    memcpy(rec, base, bl);
    el = strlen(ext);
    if (el > 3)
        el = 3;
    memcpy(rec + 8, ext, el);
    rec[11] = item->is_dir ? 0x10 : 0x20;
    if (!item->is_dir) {
        unsigned long size = 0;
        host_stat(item->host, NULL, &size);
        rec[28] = (uint8_t)(size & 0xFF);
        rec[29] = (uint8_t)((size >> 8) & 0xFF);
        rec[30] = (uint8_t)((size >> 16) & 0xFF);
        rec[31] = (uint8_t)((size >> 24) & 0xFF);
    }
}

static void enum_next(CH376 *c)
{
    if (c->enum_idx >= c->enum_count) {
        c->int_status = ST_MISS_FILE; /* fim da enumeracao */
        return;
    }
    dir_record(&c->enum_items[c->enum_idx], c->pending);
    c->pending_len = 32;
    c->enum_idx++;
    c->int_status = ST_DISK_READ;
}

/* FILE_OPEN com '*': mascara por prefixo (texto antes do '*'),
 * filhos diretos do diretorio base ordenados, com "." e ".."
 * na frente quando fora da raiz. Igual ao Python, inclusive
 * "*.TXT" listar tudo (prefixo vazio). */
static void enum_start(CH376 *c, const char *raw)
{
    char prefix[256];
    char base[256];
    char base_host[1024];
    const char *star = strchr(raw, '*');
    size_t plen = star ? (size_t)(star - raw) : strlen(raw);
    CH376EnumItem *items = NULL;
    int n = 0, i;

    if (plen >= sizeof(prefix))
        plen = sizeof(prefix) - 1;
    memcpy(prefix, raw, plen);
    prefix[plen] = '\0';
    if (prefix[0] == '/')
        base[0] = '\0';
    else
        copy_str(base, c->cwd, sizeof(base));
    /* prefix = prefix.lstrip('/').upper() */
    {
        const char *p = prefix;
        char tmp[256];
        while (*p == '/')
            p++;
        upper_copy(tmp, p, sizeof(tmp));
        copy_str(prefix, tmp, sizeof(prefix));
    }

    enum_clear(c);
    close_open(c);
    logical_to_host(c, base, base_host, sizeof(base_host));
    if (base[0] != '\0') {
        char parent[256];
        char parent_host[1024];
        char *slash;
        copy_str(parent, base, sizeof(parent));
        slash = strrchr(parent, '/');
        if (slash != NULL)
            *slash = '\0';
        else
            parent[0] = '\0';
        logical_to_host(c, parent, parent_host, sizeof(parent_host));
        enum_push(c, ".", base_host, 1);
        enum_push(c, "..", parent_host, 1);
    }
    if (list_dir(base_host, &items, &n)) {
        for (i = 0; i < n; i++) {
            char upper[64];
            upper_copy(upper, items[i].name, sizeof(upper));
            copy_str(items[i].name, upper, sizeof(items[i].name));
        }
        qsort(items, (size_t)n, sizeof(*items), enum_cmp);
        for (i = 0; i < n; i++) {
            if (strncmp(items[i].name, prefix, strlen(prefix)) == 0)
                enum_push(c, items[i].name, items[i].host,
                          items[i].is_dir);
        }
        free(items);
    }
    c->enum_idx = 0;
    enum_next(c);
}

/* ---------------------------------------------------------------- */
/* Operacoes de arquivo                                             */
/* ---------------------------------------------------------------- */

static void file_open_cmd(CH376 *c)
{
    char logical[256];
    char host[1024];
    int is_dir = 0;

    if (!c->card) {
        c->int_status = ST_DISCON;
        return;
    }
    if (strchr(c->name, '*') != NULL) {
        enum_start(c, c->name);
        return;
    }
    enum_clear(c);
    if (!resolve_name(c, c->name, logical, sizeof(logical))) {
        close_open(c);
        c->int_status = ST_MISS_FILE;
        return;
    }
    if (logical[0] == '\0') {
        close_open(c);
        c->cwd[0] = '\0';
        c->int_status = ST_OPEN_DIR; /* raiz */
        return;
    }
    logical_to_host(c, logical, host, sizeof(host));
    if (!host_stat(host, &is_dir, NULL)) {
        close_open(c);
        c->int_status = ST_MISS_FILE;
        return;
    }
    if (is_dir) {
        close_open(c);
        copy_str(c->cwd, logical, sizeof(c->cwd));
        c->int_status = ST_OPEN_DIR; /* entrou no diretorio */
        return;
    }
    /* Arquivo: reabrir o mesmo so volta a posicao p/ 0. */
    if (c->has_open && ascii_iequal(c->open_name, logical)) {
        c->open_pos = 0;
        c->int_status = ST_SUCCESS;
        return;
    }
    {
        FILE *fp = fopen(host, "r+b");
        if (fp == NULL)
            fp = fopen(host, "rb"); /* somente leitura */
        if (fp == NULL) {
            close_open(c);
            c->int_status = ST_MISS_FILE;
            return;
        }
        close_open(c);
        c->fp = fp;
        c->has_open = 1;
        c->open_pos = 0;
        copy_str(c->open_name, logical, sizeof(c->open_name));
        copy_str(c->open_host, host, sizeof(c->open_host));
        c->int_status = ST_SUCCESS;
    }
}

static void file_create_cmd(CH376 *c)
{
    char logical[256];
    char host[1024];
    int is_dir = 0;
    FILE *fp;

    if (!c->card) {
        c->int_status = ST_DISCON;
        return;
    }
    if (!resolve_name(c, c->name, logical, sizeof(logical)) ||
        logical[0] == '\0') {
        c->int_status = ST_FOUND_NAME;
        return;
    }
    logical_to_host(c, logical, host, sizeof(host));
    if (host_stat(host, &is_dir, NULL) && is_dir) {
        c->int_status = ST_FOUND_NAME;
        return;
    }
    ensure_parent(host); /* como o _sync do Python: cria os pais */
    if (c->has_open && ascii_iequal(c->open_name, logical))
        close_open(c); /* truncar o arquivo aberto: fecha antes */
    fp = fopen(host, "w+b"); /* apaga se existe */
    if (fp == NULL) {
        c->int_status = ST_FOUND_NAME;
        return;
    }
    close_open(c);
    c->fp = fp;
    c->has_open = 1;
    c->open_pos = 0;
    copy_str(c->open_name, logical, sizeof(c->open_name));
    copy_str(c->open_host, host, sizeof(c->open_host));
    enum_clear(c);
    c->int_status = ST_SUCCESS;
}

static void dir_create_cmd(CH376 *c)
{
    char logical[256];
    char host[1024];
    int is_dir = 0;

    if (!c->card) {
        c->int_status = ST_DISCON;
        return;
    }
    if (!resolve_name(c, c->name, logical, sizeof(logical))) {
        c->int_status = ST_FOUND_NAME;
        return;
    }
    if (logical[0] == '\0') { /* raiz ja existe: entra nela */
        close_open(c);
        c->cwd[0] = '\0';
        c->int_status = ST_OPEN_DIR;
        return;
    }
    logical_to_host(c, logical, host, sizeof(host));
    if (host_stat(host, &is_dir, NULL) && !is_dir) {
        c->int_status = ST_FOUND_NAME; /* existe arquivo com o nome */
        return;
    }
    if (!mkdir_p(host)) {
        c->int_status = ST_FOUND_NAME;
        return;
    }
    close_open(c);
    copy_str(c->cwd, logical, sizeof(c->cwd));
    c->int_status = ST_OPEN_DIR; /* cria e abre (entra) */
}

static void file_erase_cmd(CH376 *c)
{
    char logical[256];
    char host[1024];
    int is_dir = 0;

    /* Como no Python: arquivo aberto tem precedencia sobre o nome,
     * e nao ha checagem de cartao. */
    if (c->has_open) {
        copy_str(host, c->open_host, sizeof(host));
        close_open(c); /* Windows nao apaga arquivo aberto */
        c->int_status = host_delete_file(host) ? ST_SUCCESS
                                               : ST_MISS_FILE;
        return;
    }
    if (!resolve_name(c, c->name, logical, sizeof(logical)) ||
        logical[0] == '\0') {
        c->int_status = ST_MISS_FILE;
        return;
    }
    logical_to_host(c, logical, host, sizeof(host));
    if (!host_stat(host, &is_dir, NULL)) {
        c->int_status = ST_MISS_FILE;
    } else if (is_dir) {
        c->int_status = delete_tree(host) ? ST_SUCCESS : ST_MISS_FILE;
    } else {
        c->int_status = host_delete_file(host) ? ST_SUCCESS
                                               : ST_MISS_FILE;
    }
}

static void read_step(CH376 *c)
{
    unsigned long size, avail;
    long n;
    size_t got;

    if (!c->has_open || c->fp == NULL) {
        c->int_status = ST_DISK_ERR;
        return;
    }
    size = open_size(c);
    avail = (unsigned long)c->open_pos < size
                ? size - (unsigned long)c->open_pos
                : 0;
    n = c->read_left;
    if (n > 255)
        n = 255;
    if ((unsigned long)n > avail)
        n = (long)avail;
    if (n <= 0) {
        c->int_status = ST_SUCCESS; /* pedido cumprido ou EOF */
        return;
    }
    fflush(c->fp);
    if (fseek(c->fp, c->open_pos, SEEK_SET) != 0) {
        c->int_status = ST_DISK_ERR;
        return;
    }
    got = fread(c->pending, 1, (size_t)n, c->fp);
    if (got == 0) {
        c->int_status = ST_SUCCESS;
        return;
    }
    c->pending_len = (int)got;
    c->open_pos += (long)got;
    c->read_left -= (long)got;
    c->int_status = ST_DISK_READ;
}

static void write_step(CH376 *c)
{
    if (c->write_left <= 0) {
        c->int_status = ST_SUCCESS;
        return;
    }
    c->write_req = c->write_left > 255 ? 255 : (int)c->write_left;
    c->int_status = ST_DISK_WRITE;
}

/* ---------------------------------------------------------------- */
/* Comandos e dados                                                 */
/* ---------------------------------------------------------------- */

static void command(CH376 *c, uint8_t cmd)
{
    c->cmd = cmd;
    c->data_len = 0;
    switch (cmd) {
    case 0x22: /* GET_STATUS */
        queue_byte(c, c->int_status >= 0 ? (uint8_t)c->int_status
                                         : ST_SUCCESS);
        c->int_status = -1;
        break;
    case 0x27: /* RD_USB_DATA0: comprimento + bloco */
        c->read_queue[0] = (uint8_t)c->pending_len;
        memcpy(c->read_queue + 1, c->pending, (size_t)c->pending_len);
        c->rq_len = c->pending_len + 1;
        c->rq_pos = 0;
        c->pending_len = 0;
        break;
    case 0x2D: /* WR_REQ_DATA: comprimento pedido; dados a seguir */
        queue_byte(c, (uint8_t)c->write_req);
        break;
    case 0x31: /* DISK_MOUNT */
        if (c->card) {
            memset(c->pending, 0, 36);
            c->pending_len = 36;
            c->int_status = ST_SUCCESS;
            c->cwd[0] = '\0';
            close_open(c);
        } else {
            c->int_status = ST_DISCON;
        }
        break;
    case 0x32: /* FILE_OPEN / enumeracao */
        file_open_cmd(c);
        break;
    case 0x33: /* FILE_ENUM_GO */
        enum_next(c);
        break;
    case 0x34: /* FILE_CREATE */
        file_create_cmd(c);
        break;
    case 0x40: /* DIR_CREATE */
        dir_create_cmd(c);
        break;
    case 0x3B: /* BYTE_RD_GO */
        read_step(c);
        break;
    case 0x3D: /* BYTE_WR_GO */
        write_step(c);
        break;
    case 0x35: /* FILE_ERASE */
        file_erase_cmd(c);
        break;
    case 0x3E: /* DISK_CAPACITY */
        set_pending_u32le(c, 65536UL);
        c->int_status = c->card ? ST_SUCCESS : ST_DISCON;
        break;
    case 0x3F: /* DISK_QUERY */
        set_pending_u32le(c, 65536UL);
        c->pending[4] = (uint8_t)(65000UL & 0xFF);
        c->pending[5] = (uint8_t)((65000UL >> 8) & 0xFF);
        c->pending[6] = 0;
        c->pending[7] = 0;
        c->pending[8] = 3;
        c->pending_len = 9;
        c->int_status = c->card ? ST_SUCCESS : ST_DISCON;
        break;
    default:
        /* Demais comandos recebem dados em data() (ou sao
         * ignorados, como no Python). */
        break;
    }
}

static void data(CH376 *c, uint8_t val)
{
    int len;
    if (c->data_len < (int)sizeof(c->data_in))
        c->data_in[c->data_len] = val;
    c->data_len++;
    len = c->data_len;

    switch (c->cmd) {
    case 0x06: /* CHECK_EXIST -> complemento */
        queue_byte(c, (uint8_t)(val ^ 0xFF));
        break;
    case 0x15: /* SET_USB_MODE */
        queue_byte(c, val == 3 ? 0x51 : 0x5F);
        break;
    case 0x2F: /* SET_FILE_NAME (ASCIIZ) */
        if (val == 0) {
            int n = len - 1;
            if (n >= (int)sizeof(c->name))
                n = (int)sizeof(c->name) - 1;
            memcpy(c->name, c->data_in, (size_t)n);
            c->name[n] = '\0';
        }
        break;
    case 0x36: /* FILE_CLOSE (dado: 1 = atualiza tamanho) */
        close_open(c); /* fclose grava; tamanho ja esta no host */
        c->int_status = ST_SUCCESS;
        break;
    case 0x0C: /* GET_FILE_SIZE (dado $68) */
        queue_u32le(c, c->has_open ? open_size(c) : 0xFFFFFFFFUL);
        break;
    case 0x39: /* BYTE_LOCATE (4 bytes LE) */
        if (len == 4) {
            unsigned long off = (unsigned long)c->data_in[0] |
                                ((unsigned long)c->data_in[1] << 8) |
                                ((unsigned long)c->data_in[2] << 16) |
                                ((unsigned long)c->data_in[3] << 24);
            unsigned long size = open_size(c);
            unsigned long pos = off == 0xFFFFFFFFUL
                                    ? size
                                    : (off < size ? off : size);
            c->open_pos = (long)pos;
            set_pending_u32le(c, pos >= size ? 0xFFFFFFFFUL : 0);
            c->int_status = ST_SUCCESS;
        }
        break;
    case 0x3A: /* BYTE_READ (2 bytes LE) */
        if (len == 2) {
            c->read_left = c->data_in[0] | (c->data_in[1] << 8);
            read_step(c);
        }
        break;
    case 0x3C: /* BYTE_WRITE (2 bytes LE) */
        if (len == 2) {
            c->write_left = c->data_in[0] | (c->data_in[1] << 8);
            write_step(c);
        }
        break;
    case 0x2D: /* WR_REQ_DATA: bytes do bloco */
        if (c->has_open && c->fp != NULL && c->write_req > 0) {
            /* fseek sempre: garante a posicao e a transicao
             * leitura->escrita do stream (custo irrelevante). */
            fseek(c->fp, c->open_pos, SEEK_SET);
            fputc(val, c->fp); /* pos > tamanho: gap vira zeros */
            c->open_pos++;
            c->write_req--;
            c->write_left--;
            if (c->write_req == 0)
                fflush(c->fp); /* _sync do Python */
        }
        break;
    default:
        break;
    }
}

/* ---------------------------------------------------------------- */
/* Interface publica                                                */
/* ---------------------------------------------------------------- */

void ch376_init(CH376 *c, const char *folder)
{
    if (c == NULL)
        return;
    if (c->magic == CH376_MAGIC) { /* reinit: libera o anterior */
        close_open(c);
        enum_clear(c);
    }
    memset(c, 0, sizeof(*c));
    c->magic = CH376_MAGIC;
    copy_str(c->folder,
             (folder != NULL && folder[0] != '\0') ? folder : ".",
             sizeof(c->folder));
    c->card = 1;
    c->cmd = -1;
    c->int_status = -1;
    mkdir_p(c->folder); /* cria a pasta do SD se nao existir */
}

void ch376_set_card(CH376 *c, int present)
{
    if (c != NULL)
        c->card = present != 0;
}

uint8_t ch376_in(CH376 *c, int port)
{
    if (c == NULL)
        return 0xFF;
    port &= 0xFF;
    if (port == 0x09) /* status: bit7 INT# (baixo = pendente) */
        return c->int_status >= 0 ? 0x00 : 0x80;
    if (port == 0x08) { /* dados */
        if (c->rq_pos < c->rq_len)
            return c->read_queue[c->rq_pos++];
        return 0xFF;
    }
    return 0xFF;
}

void ch376_out(CH376 *c, int port, uint8_t val)
{
    if (c == NULL)
        return;
    port &= 0xFF;
    if (port == 0x09)
        command(c, val);
    else if (port == 0x08)
        data(c, val);
}
