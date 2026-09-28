# -*- coding: utf-8 -*-
"""
gerar_face_asm.py
-------------------
Ponto de entrada. Gera um arquivo .asm (PS1 / armips) animando polígonos
extraídos de expressões faciais capturadas AO VIVO pela webcam.

Exemplos de uso:

    # captura manual: 6 expressões (aperte ESPACO pra cada uma), malha leve, colorido
    python gerar_face_asm.py --frames 6 --density low --mode polygon -o FaceAnim.asm

    # captura automatica de 12 frames a cada 0.3s (ex.: um piscar de olhos)
    # (dentro da janela, aperte a tecla A para iniciar o modo automatico)
    python gerar_face_asm.py --frames 12 --interval 0.3 -o Piscada.asm

    # malha mais detalhada, animacao mais lenta (mais VBlanks por frame)
    python gerar_face_asm.py --frames 8 --density medium --hold 10 -o Expressoes.asm

    # MODO INFINITO: sem numero fixo de quadros, grava enquanto voce quiser
    # (aperte ESPACO/A para capturar e Q quando quiser parar e gerar o .asm)
    python gerar_face_asm.py --infinite --density low -o SessaoLonga.asm
"""
from __future__ import annotations
import argparse
import os
import sys
from typing import List, Tuple

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from psx_face_core import CapturedFrame, build_full_program  # noqa: E402


def _parse_rgb(value: str, flag_name: str) -> Tuple[int, int, int]:
    try:
        parts = tuple(int(v.strip()) for v in value.split(","))
        if len(parts) != 3 or any(not (0 <= v <= 255) for v in parts):
            raise ValueError
        return parts  # type: ignore[return-value]
    except ValueError:
        raise SystemExit(f"{flag_name} invalido: {value!r} (use 'R,G,B' com valores 0-255, ex.: 200,60,60)")


def _generate(frames: List[CapturedFrame], args):
    def progress(i, n):
        print(f"  gerando frame {i}/{n}...")

    max_points = None if args.max_points <= 0 else args.max_points
    grid_color = _parse_rgb(args.grid_color, "--grid-color")
    color = _parse_rgb(args.color, "--color")
    color2 = _parse_rgb(args.color2, "--color2") if args.color2 else None

    text, stats = build_full_program(
        frames,
        density=args.density,
        mode=args.mode,
        hold_vblanks=args.hold,
        exe_path=args.exe_path,
        max_primitives_per_frame=args.max_primitives,
        max_points=max_points,
        hollow=not args.no_hollow,
        color_mode=args.color_mode,
        color=color,
        color2=color2,
        grid=args.grid,
        grid_step=args.grid_step,
        grid_color=grid_color,
        progress_cb=progress,
    )
    with open(args.output, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)

    print("\n=== OK ===")
    for k, v in stats.items():
        print(f"  {k}: {v}")
    print(f"Arquivo gerado: {os.path.abspath(args.output)}")
    print("Monte/compile com armips (mesma ferramenta usada no testeLinhas.asm) para obter o .exe do PS1.")


def build_parser():
    p = argparse.ArgumentParser(
        description="Captura expressoes faciais AO VIVO pela webcam e gera uma animacao "
                    "de poligonos em ASM (armips) para o PS1."
    )
    p.add_argument("-o", "--output", default="FaceAnim.asm", help="arquivo .asm de saida")
    p.add_argument("--density", choices=["minimal", "low", "medium", "high"], default="low",
                   help="quantidade de pontos do contorno facial usada como base "
                        "(minimal=~32, low=~64, medium=~240, high=468) antes do --max-points")
    p.add_argument("--max-points", type=int, default=48,
                   help="teto de pontos de landmark (reduz diretamente o numero de poligonos; "
                        "use 0 ou um valor negativo para nao limitar). Os pontos dos contornos "
                        "de boca/olhos sempre entram, alem desse teto, para os buracos ficarem certos.")
    p.add_argument("--mode", choices=["polygon", "wireframe"], default="polygon",
                   help="polygon = triangulos GPU coloridos (GP0 20h); wireframe = so as arestas (GP0 40h)")
    p.add_argument("--hold", type=int, default=6,
                   help="quantos VBlanks cada frame fica visivel (60Hz/hold = fps aproximado)")
    p.add_argument("--exe-path", default=r"\RelPSX\FaceAnim.exe", help="caminho interno do .create do armips")
    p.add_argument("--max-primitives", type=int, default=None,
                   help="limite de seguranca de triangulos/linhas por frame")

    hollow_group = p.add_mutually_exclusive_group()
    hollow_group.add_argument("--hollow", dest="no_hollow", action="store_false", default=False,
                               help="boca e olhos ficam VAZIOS, sem poligono/linha dentro (padrao)")
    hollow_group.add_argument("--no-hollow", dest="no_hollow", action="store_true",
                               help="preenche a boca e os olhos normalmente (sem buraco)")

    p.add_argument("--color-mode", choices=["solid", "sampled", "gradient"], default="solid",
                   help="solid = uma cor fixa para tudo (padrao, NAO usa cor real da webcam); "
                        "sampled = cor real amostrada da webcam; "
                        "gradient = degrade entre --color (topo) e --color2 (base)")
    p.add_argument("--color", default="255,255,255",
                   help="cor principal 'R,G,B' (0-255) usada em solid/gradient. Padrao: branco.")
    p.add_argument("--color2", default=None,
                   help="segunda cor 'R,G,B' (0-255), usada so no color-mode=gradient (base da tela). "
                        "Se omitido, e derivada automaticamente de --color.")

    grid_group = p.add_mutually_exclusive_group()
    grid_group.add_argument("--grid", dest="grid", action="store_true", default=True,
                             help="desenha uma grade de referencia na TELA DO PS1 (padrao: ativado)")
    grid_group.add_argument("--no-grid", dest="grid", action="store_false",
                             help="desativa a grade de referencia na tela do PS1")
    p.add_argument("--grid-step", type=int, default=40,
                   help="espacamento em pixels entre as linhas da grade do PS1 (320x240 -> 40px = 8x6 celulas)")
    p.add_argument("--grid-color", default="60,60,60",
                   help="cor da grade do PS1 'R,G,B' (0-255), ex.: 80,80,80 para mais visivel")

    preview_group = p.add_mutually_exclusive_group()
    preview_group.add_argument("--preview-grid", dest="preview_grid", action="store_true", default=True,
                                help="mostra a grade/area segura na JANELA DA WEBCAM (padrao: ativado)")
    preview_group.add_argument("--no-preview-grid", dest="preview_grid", action="store_false",
                                help="esconde a grade/area segura na janela da webcam")
    p.add_argument("--preview-cols", type=int, default=8, help="colunas da grade mostrada na webcam")
    p.add_argument("--preview-rows", type=int, default=6, help="linhas da grade mostrada na webcam")
    p.add_argument("--preview-margin", type=float, default=0.08,
                   help="margem (0-0.4) da area segura mostrada na webcam em relacao ao quadro da camera")

    p.add_argument("--frames", type=int, default=8,
                   help="quantos frames capturar antes de gerar o .asm (ignorado se --infinite for usado)")
    p.add_argument("--infinite", action="store_true",
                   help="MODO INFINITO: nao limita o numero de quadros; a captura continua ate "
                        "voce apertar Q. Util para sessoes longas e livres de expressoes.")
    p.add_argument("--camera", type=int, default=0, help="indice da camera (cv2.VideoCapture)")
    p.add_argument("--no-mirror", action="store_true", help="nao espelhar a imagem da webcam")
    p.add_argument("--interval", type=float, default=0.35,
                   help="intervalo (s) entre capturas quando o modo automatico (tecla A) estiver ativo")
    return p


def main(argv=None):
    parser = build_parser()
    args = parser.parse_args(argv)

    from capture_webcam import capture_frames
    frames = capture_frames(
        camera_index=args.camera,
        target_frames=None if args.infinite else args.frames,
        mirror=not args.no_mirror,
        auto_interval=args.interval,
        show_grid=args.preview_grid,
        grid_cols=args.preview_cols,
        grid_rows=args.preview_rows,
        safe_margin_pct=args.preview_margin,
    )
    print(f"\nCaptura finalizada com {len(frames)} quadros. Gerando .asm...")
    _generate(frames, args)


if __name__ == "__main__":
    main()