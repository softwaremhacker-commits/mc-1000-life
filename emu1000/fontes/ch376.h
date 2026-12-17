/*
 * ch376.h - Simulador CH376 em nivel de porta/comando (C99 portatil).
 *
 * Porte de ch376_sim.py (provado contra a ROM MC-1000B), com uma
 * diferenca: em vez de FAT em memoria, opera direto nos arquivos
 * reais da pasta do "SD" no host, para o usuario ver os arquivos.
 *
 * Portas: $08 dados, $09 comando/status (bit7 = INT# ativo baixo,
 * bit4 = busy; como as operacoes sao imediatas, busy nunca sobe,
 * igual ao modelo Python). Nomes 8.3 maiusculos, '/' inicial =
 * raiz, sem barra = diretorio atual, DISK_MOUNT volta p/ a raiz.
 *
 * A struct e completa para embutir (estatica/global de preferencia).
 * ch376_init pode ser chamado de novo na mesma struct (troca a
 * pasta); na primeira chamada a struct nao precisa estar zerada.
 */
#ifndef CH376_H
#define CH376_H

#include <stdint.h>
#include <stdio.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Item de enumeracao (FILE_OPEN com '*'): nome 8.3 maiusculo,
 * caminho real no host (p/ tamanho) e flag de diretorio. */
typedef struct {
    char name[64];
    char host[768];
    int is_dir;
} CH376EnumItem;

typedef struct CH376 {
    unsigned long magic;        /* detecta struct ja inicializada */
    char folder[512];           /* pasta do SD no host */
    char cwd[256];              /* diretorio atual logico ("" = raiz) */
    char name[256];             /* ultimo SET_FILE_NAME */
    char open_name[256];        /* arquivo aberto (logico) */
    char open_host[768];        /* arquivo aberto (caminho no host) */
    FILE *fp;                   /* handle do arquivo aberto */
    long open_pos;              /* posicao atual no arquivo aberto */
    int has_open;               /* ha arquivo aberto */
    int card;                   /* cartao inserido */
    int cmd;                    /* comando corrente (-1 = nenhum) */
    uint8_t data_in[256];       /* bytes de dados do comando corrente */
    int data_len;
    uint8_t read_queue[260];    /* resposta imediata (porta de dados) */
    int rq_len;
    int rq_pos;
    uint8_t pending[256];       /* bloco p/ RD_USB_DATA0 */
    int pending_len;
    int int_status;             /* status pendente, -1 = nenhum */
    CH376EnumItem *enum_items;  /* enumeracao corrente (malloc) */
    int enum_count;
    int enum_cap;
    int enum_idx;
    long read_left;             /* BYTE_READ: bytes restantes */
    long write_left;            /* BYTE_WRITE: bytes restantes */
    int write_req;              /* bytes aguardados via WR_REQ_DATA */
} CH376;

/* folder = pasta do SD no host; cria se nao existir.
 * Cartao comeca inserido. */
void ch376_init(CH376 *c, const char *folder);

/* port 0x08 dados, 0x09 status. */
uint8_t ch376_in(CH376 *c, int port);
void ch376_out(CH376 *c, int port, uint8_t val);

/* Cartao inserido (present != 0) ou ausente. */
void ch376_set_card(CH376 *c, int present);

#ifdef __cplusplus
}
#endif

#endif /* CH376_H */
