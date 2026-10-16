import struct
import argparse
from PIL import Image
import os

def color_to_psx_rgb(r, g, b):
    """Converte cores de 8 bits para o formato RGB de 5 bits do PSX (0-31)."""
    r5 = r >> 3
    g5 = g >> 3
    b5 = b >> 3
    return (b5 << 10) | (g5 << 5) | r5

def generate_psx_asm(image_path, resolution, output_basename, base_addr=0x80020000, ot_size=1024):
    """
    Gera um arquivo .asm completo contendo:
      - Constantes
      - Tabela OT
      - Dados dos polígonos (Gouraud Shading)
      - Rotina DrawImage (envio via DMA2 Linked-List)
    """
    try:
        img = Image.open(image_path).convert('RGB')
    except Exception as e:
        print(f"Erro ao abrir a imagem: {e}")
        return

    # Redimensiona para a grade de polígonos
    img = img.resize((resolution * 16, resolution * 16), Image.LANCZOS)
    pixels = img.load()

    num_polygons = resolution * resolution
    print(f"Gerando {num_polygons} polígonos ({resolution}x{resolution})...")

    # Cada polígono Gouraud (GP0 0x38) usa 8 palavras (32 bytes)
    polygon_packet_size = 8   # palavras
    packet_total_size = polygon_packet_size + 1  # +1 = cabeçalho da lista ligada

    # --- Passo 1: Coleta os dados dos polígonos ---
    packets = []
    current_addr = base_addr

    for y in range(resolution):
        for x in range(resolution):
            x0, y0 = x * 16, y * 16
            x1, y1 = x0 + 15, y0
            x2, y2 = x0 + 15, y0 + 15
            x3, y3 = x0, y0 + 15

            c0 = pixels[x0, y0]
            c1 = pixels[x1, y1]
            c2 = pixels[x2, y2]
            c3 = pixels[x3, y3]

            color0 = color_to_psx_rgb(*c0)
            color1 = color_to_psx_rgb(*c1)
            color2 = color_to_psx_rgb(*c2)
            color3 = color_to_psx_rgb(*c3)

            # Monta as 8 palavras (32 bits cada)
            words = [
                0x38000000 | color0,           # Comando GP0(0x38) + Cor0
                ((y0 & 0xFFFF) << 16) | (x0 & 0xFFFF),  # Vertex0
                color1,                        # Cor1
                ((y1 & 0xFFFF) << 16) | (x1 & 0xFFFF),  # Vertex1
                color2,                        # Cor2
                ((y2 & 0xFFFF) << 16) | (x2 & 0xFFFF),  # Vertex2
                color3,                        # Cor3
                ((y3 & 0xFFFF) << 16) | (x3 & 0xFFFF),  # Vertex3
            ]

            packets.append({
                'words': words,
                'addr': current_addr,                    # Endereço do cabeçalho
                'ot_index': (y * 16) % ot_size,          # Ordena por Y
                'size': polygon_packet_size              # Tamanho em palavras
            })
            current_addr += (packet_total_size * 4)      # Avança 1 cabeçalho + 8 palavras

    # --- Passo 2: Constrói a lista ligada (OT) ---
    ot = [0xFFFFFF] * ot_size  # Inicia todas as entradas com terminador (0xFFFFFF)

    # Buffer final com os dados (cabeçalho + pacote, para cada polígono)
    final_data = []

    for p in packets:
        # Cabeçalho da lista ligada: [Endereço do próximo (24 bits)] [Tamanho (8 bits)]
        next_addr = ot[p['ot_index']]
        tag = (next_addr & 0xFFFFFF) | ((p['size'] & 0xFF) << 24)

        final_data.append(tag)
        final_data.extend(p['words'])

        # Atualiza a OT para apontar para este pacote
        ot[p['ot_index']] = p['addr']

    # --- Passo 3: Escreve o arquivo .asm ---
    asm_filename = f"{output_basename}.asm"
    with open(asm_filename, 'w') as f:
        f.write("; ============================================================\n")
        f.write("; Arquivo gerado automaticamente por png2asm.py\n")
        f.write(f"; Imagem original : {os.path.basename(image_path)}\n")
        f.write(f"; Resolução       : {resolution}x{resolution} polígonos\n")
        f.write(f"; Total polígonos : {num_polygons}\n")
        f.write("; ============================================================\n\n")

        # Constantes
        f.write(f"POLYGON_DATA_ADDR equ 0x{base_addr:08X}\n")
        f.write(f"OT_SIZE equ {ot_size}\n")
        f.write(f"NUM_POLYGONS equ {num_polygons}\n\n")

        # Tabela OT
        f.write("; ------------------------------------------------------------\n")
        f.write("; Ordering Table (OT)\n")
        f.write("; Cada entrada aponta para o primeiro pacote da lista ligada\n")
        f.write("; 0xFFFFFF = Fim da lista\n")
        f.write("; ------------------------------------------------------------\n")
        f.write("OT_TABLE:\n")
        for i, val in enumerate(ot):
            f.write(f"    .dw 0x{val:08X}\n")
        f.write("\n")

        # Dados dos polígonos
        f.write("; ------------------------------------------------------------\n")
        f.write("; Dados dos polígonos (cabeçalho da lista ligada + pacote)\n")
        f.write("; Cada polígono ocupa 9 palavras (36 bytes):\n")
        f.write(";   [0] Cabeçalho: [Endereço próximo | Tamanho]\n")
        f.write(";   [1] Comando GP0(0x38) + Cor0\n")
        f.write(";   [2] Vertex0 (Y<<16 | X)\n")
        f.write(";   [3] Cor1\n")
        f.write(";   [4] Vertex1\n")
        f.write(";   [5] Cor2\n")
        f.write(";   [6] Vertex2\n")
        f.write(";   [7] Cor3\n")
        f.write(";   [8] Vertex3\n")
        f.write("; ------------------------------------------------------------\n")
        f.write(f"    .org 0x{base_addr:08X}\n")
        f.write("POLYGON_DATA:\n")

        for i, word in enumerate(final_data):
            f.write(f"    .dw 0x{word:08X}")
            if i % 9 == 0:
                f.write(f"    ; Polígono {i // 9} - Cabeçalho")
            elif i % 9 == 1:
                f.write(f"    ; Polígono {i // 9} - Comando + Cor0")
            elif i % 9 == 2:
                f.write(f"    ; Polígono {i // 9} - Vertex0")
            elif i % 9 == 3:
                f.write(f"    ; Polígono {i // 9} - Cor1")
            elif i % 9 == 4:
                f.write(f"    ; Polígono {i // 9} - Vertex1")
            elif i % 9 == 5:
                f.write(f"    ; Polígono {i // 9} - Cor2")
            elif i % 9 == 6:
                f.write(f"    ; Polígono {i // 9} - Vertex2")
            elif i % 9 == 7:
                f.write(f"    ; Polígono {i // 9} - Cor3")
            elif i % 9 == 8:
                f.write(f"    ; Polígono {i // 9} - Vertex3")
            f.write("\n")

        f.write("\n")
        f.write("POLYGON_DATA_END:\n")

    print(f"Arquivo '{asm_filename}' gerado com sucesso.")
    print(f"  - {num_polygons} polígonos")
    print(f"  - OT com {ot_size} entradas")
    print(f"  - Dados em 0x{base_addr:08X}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description="Converte um PNG em um arquivo ASM (Gouraud Shading) para PSX."
    )
    parser.add_argument("input_png", help="Caminho para o arquivo PNG de entrada.")
    parser.add_argument("output_basename", help="Nome base para o arquivo .asm de saída (sem extensão).")
    parser.add_argument("--res", type=int, default=16, help="Resolução da grade (NxN polígonos). Padrão: 16.")
    parser.add_argument("--addr", type=lambda x: int(x, 0), default=0x80020000,
                        help="Endereço de carregamento na RAM. Padrão: 0x80020000.")
    parser.add_argument("--ot", type=int, default=1024,
                        help="Tamanho da Ordering Table (potência de 2). Padrão: 1024.")

    args = parser.parse_args()

    if args.res < 1 or args.res > 64:
        print("A resolução deve estar entre 1 e 64.")
        exit(1)

    if (args.ot & (args.ot - 1)) != 0:
        print("O tamanho da OT deve ser uma potência de 2 (ex: 256, 512, 1024, 2048).")
        exit(1)

    generate_psx_asm(args.input_png, args.res, args.output_basename, args.addr, args.ot)