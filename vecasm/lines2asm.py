#!/usr/bin/env python3
"""
vec2psx.py - Editor de vetores para gerar comandos GPU PSX
Uso: python vec2psx.py
"""

import tkinter as tk
from tkinter import ttk, colorchooser, filedialog, messagebox
import math
import json

# ============================================================
# Estruturas de dados
# ============================================================
class VectorLine:
    def __init__(self, x1, y1, x2, y2, color=(255,255,255), 
                 color2=None, style='mono', semi=False):
        self.x1, self.y1 = x1, y1
        self.x2, self.y2 = x2, y2
        self.color = color
        self.color2 = color2 if color2 else color
        self.style = style       # 'mono' ou 'gouraud'
        self.semi = semi         # False = opaco, True = semi-transparente

class VectorProject:
    def __init__(self):
        self.lines = []
        self.name = "untitled"
    
    def add_line(self, line):
        self.lines.append(line)
    
    def remove_line(self, index):
        if 0 <= index < len(self.lines):
            del self.lines[index]
    
    def clear(self):
        self.lines = []

# ============================================================
# Conversão de coordenadas
# ============================================================
def screen_to_psx(x, y):
    """Converte coordenadas de tela (0..320, 0..240) para PSX"""
    # Limitar a -1024..+1023
    x = max(-1024, min(1023, int(x)))
    y = max(-1024, min(1023, int(y)))
    return x, y

def psx_vertex_word(x, y):
    """Gera a word do vértice (YyyyXxxxh)"""
    x = x & 0x3FF  # 10 bits
    y = y & 0x3FF
    return ((y & 0x3FF) << 16) | (x & 0x3FF)

def rgb_to_gpu(r, g, b):
    """Formato 0x00BBGGRR"""
    return (b << 16) | (g << 8) | r

def rgb_to_gouraud(r, g, b):
    """Formato 0x00BBGGRR (sem comando)"""
    return (b << 16) | (g << 8) | r

def get_perpendicular_unit(x1, y1, x2, y2):
    """
    Retorna o vetor unitário perpendicular à direção (x1,y1)->(x2,y2).
    Usado para deslocar linhas paralelas (efeito de pincel).
    Se a linha tiver comprimento zero, retorna (0, 0).
    """
    dx = x2 - x1
    dy = y2 - y1
    length = math.hypot(dx, dy)
    if length == 0:
        return (0.0, 0.0)
    # Perpendicular: gira 90 graus (-dy, dx), normalizado
    return (-dy / length, dx / length)

def compute_brush_offsets(brush_size, spacing=1.0):
    """
    Dado um tamanho de pincel (nº de linhas paralelas), retorna a lista
    de offsets (em unidades de tela virtual) centralizados em 0.
    brush_size=1 -> [0.0]                  (uma única linha, sem offset)
    brush_size=2 -> [-0.5, 0.5]  * spacing
    brush_size=3 -> [-1, 0, 1]   * spacing
    etc.
    """
    if brush_size <= 1:
        return [0.0]
    offsets = []
    for i in range(brush_size):
        offsets.append((i - (brush_size - 1) / 2.0) * spacing)
    return offsets

# ============================================================
# Gerador de código ASM
# ============================================================
class ASMGenerator:
    def __init__(self, project):
        self.project = project
        self.lines_asm = []
    
    def generate(self, method='individual'):
        """
        Métodos:
          'individual' - Uma linha GP0 por linha
          'polyline'   - Agrupa linhas conectadas em poly-lines
          'optimized'  - Detecta e otimiza padrões
        """
        self.lines_asm = []
        
        # Header PS-X EXE
        self._add_header()
        
        # Inicialização da GPU
        self._add_gpu_init()
        
        # Limpar tela
        self._add_clear_screen()
        
        # Gerar código das linhas
        if method == 'individual':
            self._generate_individual()
        elif method == 'polyline':
            self._generate_polyline()
        elif method == 'optimized':
            self._generate_optimized()
        
        # Loop infinito
        self._add_inf_loop()
        
        return '\n'.join(self.lines_asm)
    
    def _add_header(self):
        self.lines_asm.extend([
            '.psx',
            '.create "\\RelPSX\\Vetores.exe", 0x80010000-0x800',
            '',
            '    .org 0x80010000-0x800',
            '',
            '    .db "PS-X EXE"',
            '    .dw 0',
            '    .dw 0',
            '    .dw 0x80010000',
            '    .dw 0xFFFFFFFF',
            '    .dw 0x80010000',
            '    .dw ProgramEnd-ProgramStart',
            '    .dw 0',
            '    .dw 0',
            '    .dw 0',
            '    .dw 0',
            '    .dw 0x801FFF00',
            '',
            '    .org 0x80010000',
            '',
            'ProgramStart:',
            ''
        ])
    
    def _add_gpu_init(self):
        self.lines_asm.extend([
            '; ============================================================',
            '; Inicialização da GPU',
            '; ============================================================',
            '    lui     t3, 0x1F80                  ; IO_BASE',
            '',
            '    ; Reset GPU',
            '    li      t0, 0x00000000',
            '    sw      t0, 0x1814(t3)',
            '    ; Display Enable',
            '    li      t0, 0x03000000',
            '    sw      t0, 0x1814(t3)',
            '    ; Display Mode 320x240 16bpp NTSC',
            '    li      t0, 0x08000001',
            '    sw      t0, 0x1814(t3)',
            '    ; H Display Range',
            '    li      t0, 0x06C60260',
            '    sw      t0, 0x1814(t3)',
            '    ; V Display Range',
            '    li      t0, 0x07042018',
            '    sw      t0, 0x1814(t3)',
            '',
            '    ; Texpage',
            '    li      t0, 0xE1000400',
            '    sw      t0, 0x1810(t3)',
            '    ; Drawing Area TL',
            '    li      t0, 0xE3000000',
            '    sw      t0, 0x1810(t3)',
            '    ; Drawing Area BR',
            '    li      t0, 0xE403BD3F',
            '    sw      t0, 0x1810(t3)',
            '    ; Drawing Offset',
            '    li      t0, 0xE5000000',
            '    sw      t0, 0x1810(t3)',
            '',
            '    li      sp, 0x801FFF00',
            ''
        ])
    
    def _add_clear_screen(self):
        self.lines_asm.extend([
            '; ============================================================',
            '; Limpar tela (fundo preto)',
            '; ============================================================',
            '    li      t0, 0x02000000              ; Fill Rectangle, preto',
            '    sw      t0, 0x1810(t3)',
            '    li      t0, 0x00000000              ; Top-left (0,0)',
            '    sw      t0, 0x1810(t3)',
            '    li      t0, 0x00F00140              ; Height=240, Width=320',
            '    sw      t0, 0x1810(t3)',
            ''
        ])
    
    def _generate_individual(self):
        """Uma linha GP0 por cada linha do projeto"""
        self.lines_asm.append('; ============================================================')
        self.lines_asm.append('; Desenhar linhas (método: individual)')
        self.lines_asm.append('; ============================================================')
        self.lines_asm.append('')
        
        for i, line in enumerate(self.project.lines):
            x1, y1 = screen_to_psx(line.x1, line.y1)
            x2, y2 = screen_to_psx(line.x2, line.y2)
            
            # Escolher comando baseado no estilo
            if line.style == 'mono':
                cmd = 0x42 if line.semi else 0x40
            else:  # gouraud
                cmd = 0x52 if line.semi else 0x50
            
            color1 = rgb_to_gpu(*line.color)
            self.lines_asm.append(f'    ; --- Linha {i}: ({x1},{y1}) -> ({x2},{y2}) ---')
            self.lines_asm.append(f'    li      t0, 0x{cmd:02X}{color1:06X}')
            self.lines_asm.append(f'    sw      t0, 0x1810(t3)')
            
            v1 = psx_vertex_word(x1, y1)
            self.lines_asm.append(f'    li      t0, 0x{v1:08X}')
            self.lines_asm.append(f'    sw      t0, 0x1810(t3)')
            
            # Se Gouraud, inserir segunda cor
            if line.style == 'gouraud':
                color2 = rgb_to_gouraud(*line.color2)
                self.lines_asm.append(f'    li      t0, 0x{color2:06X}')
                self.lines_asm.append(f'    sw      t0, 0x1810(t3)')
            
            v2 = psx_vertex_word(x2, y2)
            self.lines_asm.append(f'    li      t0, 0x{v2:08X}')
            self.lines_asm.append(f'    sw      t0, 0x1810(t3)')
            self.lines_asm.append('')
    
    def _generate_polyline(self):
        """Agrupa linhas conectadas em poly-lines"""
        self.lines_asm.append('; ============================================================')
        self.lines_asm.append('; Desenhar linhas (método: poly-line otimizado)')
        self.lines_asm.append('; ============================================================')
        self.lines_asm.append('')
        
        # Agrupar linhas conectadas
        chains = self._find_chains()
        
        for ci, chain in enumerate(chains):
            if len(chain) == 1:
                # Linha única, desenhar individualmente
                line = chain[0]
                self._emit_single_line(line, ci)
            else:
                # Poly-line
                self._emit_polyline(chain, ci)
    
    def _find_chains(self):
        """Encontra cadeias de linhas conectadas"""
        if not self.project.lines:
            return []
        
        used = [False] * len(self.project.lines)
        chains = []
        
        # Tolerância para considerar dois pontos iguais
        TOL = 1.0
        
        for i, line in enumerate(self.project.lines):
            if used[i]:
                continue
            
            chain = [line]
            used[i] = True
            
            # Estender para frente (do ponto final)
            current_end = (line.x2, line.y2)
            extended = True
            while extended:
                extended = False
                for j, other in enumerate(self.project.lines):
                    if used[j]:
                        continue
                    # Verifica se 'other' começa onde 'chain' termina
                    if (abs(other.x1 - current_end[0]) < TOL and 
                        abs(other.y1 - current_end[1]) < TOL):
                        chain.append(other)
                        used[j] = True
                        current_end = (other.x2, other.y2)
                        extended = True
                        break
                    # Verifica se 'other' termina onde 'chain' termina (invertida)
                    if (abs(other.x2 - current_end[0]) < TOL and 
                        abs(other.y2 - current_end[1]) < TOL):
                        # Inverter a linha
                        other.x1, other.x2 = other.x2, other.x1
                        other.y1, other.y2 = other.y2, other.y1
                        chain.append(other)
                        used[j] = True
                        current_end = (other.x2, other.y2)
                        extended = True
                        break
            
            chains.append(chain)
        
        return chains
    
    def _emit_single_line(self, line, idx):
        """Emite uma linha única"""
        x1, y1 = screen_to_psx(line.x1, line.y1)
        x2, y2 = screen_to_psx(line.x2, line.y2)
        
        if line.style == 'mono':
            cmd = 0x42 if line.semi else 0x40
        else:
            cmd = 0x52 if line.semi else 0x50
        
        color1 = rgb_to_gpu(*line.color)
        self.lines_asm.append(f'    ; --- Linha {idx}: ({x1},{y1}) -> ({x2},{y2}) ---')
        self.lines_asm.append(f'    li      t0, 0x{cmd:02X}{color1:06X}')
        self.lines_asm.append(f'    sw      t0, 0x1810(t3)')
        
        v1 = psx_vertex_word(x1, y1)
        self.lines_asm.append(f'    li      t0, 0x{v1:08X}')
        self.lines_asm.append(f'    sw      t0, 0x1810(t3)')
        
        if line.style == 'gouraud':
            color2 = rgb_to_gouraud(*line.color2)
            self.lines_asm.append(f'    li      t0, 0x{color2:06X}')
            self.lines_asm.append(f'    sw      t0, 0x1810(t3)')
        
        v2 = psx_vertex_word(x2, y2)
        self.lines_asm.append(f'    li      t0, 0x{v2:08X}')
        self.lines_asm.append(f'    sw      t0, 0x1810(t3)')
        self.lines_asm.append('')
    
    def _emit_polyline(self, chain, idx):
        """Emite uma poly-line"""
        first = chain[0]
        is_gouraud = first.style == 'gouraud'
        is_semi = first.semi
        
        if is_gouraud:
            cmd = 0x5A if is_semi else 0x58
        else:
            cmd = 0x4A if is_semi else 0x48
        
        self.lines_asm.append(f'    ; --- Poly-line {idx}: {len(chain)+1} vértices ---')
        
        # Primeira cor + comando
        color1 = rgb_to_gpu(*first.color)
        self.lines_asm.append(f'    li      t0, 0x{cmd:02X}{color1:06X}')
        self.lines_asm.append(f'    sw      t0, 0x1810(t3)')
        
        # Vértice inicial
        x, y = screen_to_psx(first.x1, first.y1)
        v = psx_vertex_word(x, y)
        self.lines_asm.append(f'    li      t0, 0x{v:08X}              ; V0 ({x},{y})')
        self.lines_asm.append(f'    sw      t0, 0x1810(t3)')
        
        # Vértices seguintes
        for li, line in enumerate(chain):
            if is_gouraud:
                c = rgb_to_gouraud(*line.color2)
                self.lines_asm.append(f'    li      t0, 0x{c:06X}              ; Cor {li+1}')
                self.lines_asm.append(f'    sw      t0, 0x1810(t3)')
            
            x, y = screen_to_psx(line.x2, line.y2)
            v = psx_vertex_word(x, y)
            self.lines_asm.append(f'    li      t0, 0x{v:08X}              ; V{li+1} ({x},{y})')
            self.lines_asm.append(f'    sw      t0, 0x1810(t3)')
        
        # Termination code (obrigatório para poly-lines)
        self.lines_asm.append(f'    li      t0, 0x55555555              ; Termination code')
        self.lines_asm.append(f'    sw      t0, 0x1810(t3)')
        self.lines_asm.append('')
    
    def _generate_optimized(self):
        """Otimização: junta linhas consecutivas de mesma cor em poly-lines"""
        # Agrupar por cor + estilo
        groups = {}
        for line in self.project.lines:
            key = (line.color, line.style, line.semi)
            if key not in groups:
                groups[key] = []
            groups[key].append(line)
        
        self.lines_asm.append('; ============================================================')
        self.lines_asm.append('; Desenhar linhas (método: otimizado)')
        self.lines_asm.append('; ============================================================')
        self.lines_asm.append('')
        
        idx = 0
        for key, lines in groups.items():
            for line in lines:
                self._emit_single_line(line, idx)
                idx += 1
    
    def _add_inf_loop(self):
        self.lines_asm.extend([
            '; ============================================================',
            '; Loop infinito',
            '; ============================================================',
            'InfLoop:',
            '    j       InfLoop',
            '    nop',
            '',
            '    .align 2048',
            'ProgramEnd:',
            '    .close'
        ])


# ============================================================
# Editor Gráfico com Tkinter
# ============================================================
class VectorEditor:
    def __init__(self, root):
        self.root = root
        self.root.title("Editor de Vetores PSX")
        self.root.geometry("1000x700")
        
        self.project = VectorProject()
        self.current_color = (255, 255, 255)
        self.current_color2 = (0, 0, 255)
        self.current_style = 'mono'
        self.current_semi = False
        self.drawing = False
        self.start_x = 0
        self.start_y = 0
        # Pincel: em vez de uma única linha de preview, mantemos uma lista
        # de ids de linhas de preview no canvas (uma por "cerda" do pincel).
        self.temp_lines = []
        self.selected_line = -1
        self.zoom = 2  # Fator de zoom (320x240 -> 640x480)
        # Espaçamento (em pixels virtuais) entre cerdas do pincel.
        # Definido como DoubleVar para ser controlado pela UI (ver _build_ui).
        self.spacing_var = None  # criado em _build_ui
        
        self._build_ui()
        self._bind_events()
        self._redraw()
    
    def _build_ui(self):
        # Frame principal
        main_frame = ttk.Frame(self.root)
        main_frame.pack(fill=tk.BOTH, expand=True)
        
        # Toolbar
        toolbar = ttk.Frame(main_frame)
        toolbar.pack(side=tk.TOP, fill=tk.X, padx=5, pady=5)
        
        ttk.Label(toolbar, text="Cor 1:").pack(side=tk.LEFT)
        self.color1_btn = tk.Button(toolbar, bg='#FFFFFF', width=4,
                                     command=self._pick_color1)
        self.color1_btn.pack(side=tk.LEFT, padx=2)
        
        ttk.Label(toolbar, text="Cor 2:").pack(side=tk.LEFT, padx=(10,0))
        self.color2_btn = tk.Button(toolbar, bg='#0000FF', width=4,
                                     command=self._pick_color2)
        self.color2_btn.pack(side=tk.LEFT, padx=2)
        
        ttk.Label(toolbar, text="Estilo:").pack(side=tk.LEFT, padx=(10,0))
        self.style_var = tk.StringVar(value='mono')
        style_combo = ttk.Combobox(toolbar, textvariable=self.style_var,
                                    values=['mono', 'gouraud'], width=10,
                                    state='readonly')
        style_combo.pack(side=tk.LEFT, padx=2)
        style_combo.bind('<<ComboboxSelected>>', lambda e: self._on_style_change())
        
        self.semi_var = tk.BooleanVar(value=False)
        ttk.Checkbutton(toolbar, text="Semi-transp", 
                        variable=self.semi_var,
                        command=self._on_semi_change).pack(side=tk.LEFT, padx=10)
        
        # --- Controle de Espessura do Pincel ---
        ttk.Label(toolbar, text="Espessura:").pack(side=tk.LEFT, padx=(10,0))
        self.brush_var = tk.IntVar(value=1)
        brush_spin = ttk.Spinbox(toolbar, from_=1, to=15, width=4,
                                  textvariable=self.brush_var,
                                  command=self._on_brush_change)
        brush_spin.pack(side=tk.LEFT, padx=2)
        # Também atualizar ao digitar/editar diretamente o valor
        brush_spin.bind('<KeyRelease>', lambda e: self._on_brush_change())
        brush_spin.bind('<FocusOut>', lambda e: self._on_brush_change())
        
        # --- Controle de Espaçamento entre as linhas do pincel ---
        ttk.Label(toolbar, text="Espaçamento:").pack(side=tk.LEFT, padx=(10,0))
        self.spacing_var = tk.DoubleVar(value=1.0)
        spacing_spin = ttk.Spinbox(toolbar, from_=0.5, to=20.0, increment=0.5,
                                    width=5, textvariable=self.spacing_var,
                                    command=self._on_spacing_change)
        spacing_spin.pack(side=tk.LEFT, padx=2)
        spacing_spin.bind('<KeyRelease>', lambda e: self._on_spacing_change())
        spacing_spin.bind('<FocusOut>', lambda e: self._on_spacing_change())
        
        ttk.Button(toolbar, text="Limpar", command=self._clear).pack(side=tk.LEFT, padx=5)
        ttk.Button(toolbar, text="Gerar ASM", command=self._generate).pack(side=tk.LEFT, padx=5)
        ttk.Button(toolbar, text="Salvar Projeto", command=self._save_project).pack(side=tk.LEFT, padx=5)
        ttk.Button(toolbar, text="Carregar Projeto", command=self._load_project).pack(side=tk.LEFT, padx=5)
        
        # Frame do canvas
        canvas_frame = ttk.Frame(main_frame)
        canvas_frame.pack(side=tk.LEFT, fill=tk.BOTH, expand=True, padx=5, pady=5)
        
        self.canvas = tk.Canvas(canvas_frame, width=320*self.zoom, 
                                 height=240*self.zoom, bg='black')
        self.canvas.pack(fill=tk.BOTH, expand=True)
        
        # Lista de linhas
        list_frame = ttk.Frame(main_frame)
        list_frame.pack(side=tk.RIGHT, fill=tk.Y, padx=5, pady=5)
        
        ttk.Label(list_frame, text="Linhas:").pack()
        self.line_listbox = tk.Listbox(list_frame, width=40)
        self.line_listbox.pack(fill=tk.BOTH, expand=True)
        self.line_listbox.bind('<<ListboxSelect>>', self._on_line_select)
        
        ttk.Button(list_frame, text="Remover Linha", 
                   command=self._remove_selected).pack(pady=5)
        
        # Status bar
        self.status = ttk.Label(self.root, text="Pronto", relief=tk.SUNKEN)
        self.status.pack(side=tk.BOTTOM, fill=tk.X)
    
    def _bind_events(self):
        self.canvas.bind('<Button-1>', self._on_mouse_down)
        self.canvas.bind('<B1-Motion>', self._on_mouse_move)
        self.canvas.bind('<ButtonRelease-1>', self._on_mouse_up)
    
    def _on_style_change(self):
        self.current_style = self.style_var.get()
    
    def _on_semi_change(self):
        self.current_semi = self.semi_var.get()
    
    def _on_brush_change(self):
        # Garante um valor inteiro válido dentro do intervalo permitido
        try:
            val = int(self.brush_var.get())
        except (tk.TclError, ValueError):
            return
        val = max(1, min(15, val))
        if val != self.brush_var.get():
            self.brush_var.set(val)
        # Se estiver desenhando, atualiza o preview imediatamente
        if self.drawing:
            self._update_brush_preview(self._last_event_x, self._last_event_y)
    
    def _on_spacing_change(self):
        # Garante um valor float válido dentro do intervalo permitido
        try:
            val = float(self.spacing_var.get())
        except (tk.TclError, ValueError):
            return
        val = max(0.5, min(20.0, val))
        if val != self.spacing_var.get():
            self.spacing_var.set(val)
        # Se estiver desenhando, atualiza o preview imediatamente
        if self.drawing:
            self._update_brush_preview(self._last_event_x, self._last_event_y)
    
    def _pick_color1(self):
        color = colorchooser.askcolor(color=self.current_color)[0]
        if color:
            self.current_color = tuple(int(c) for c in color)
            self.color1_btn.config(bg='#%02X%02X%02X' % self.current_color)
    
    def _pick_color2(self):
        color = colorchooser.askcolor(color=self.current_color2)[0]
        if color:
            self.current_color2 = tuple(int(c) for c in color)
            self.color2_btn.config(bg='#%02X%02X%02X' % self.current_color2)
    
    def _get_brush_size(self):
        try:
            return max(1, min(15, int(self.brush_var.get())))
        except (tk.TclError, ValueError):
            return 1
    
    def _get_brush_spacing(self):
        try:
            return max(0.5, min(20.0, float(self.spacing_var.get())))
        except (tk.TclError, ValueError):
            return 1.0
    
    def _compute_brush_lines(self, x1, y1, x2, y2):
        """
        Dado o traço central do pincel (x1,y1)->(x2,y2) em coordenadas
        virtuais (0..320, 0..240), retorna uma lista de tuplas
        (bx1, by1, bx2, by2) — uma por "cerda" do pincel, deslocadas
        perpendicularmente ao traço e centralizadas nele.
        """
        brush_size = self._get_brush_size()
        spacing = self._get_brush_spacing()
        px, py = get_perpendicular_unit(x1, y1, x2, y2)
        offsets = compute_brush_offsets(brush_size, spacing)
        
        result = []
        for off in offsets:
            ox = px * off
            oy = py * off
            result.append((x1 + ox, y1 + oy, x2 + ox, y2 + oy))
        return result
    
    def _on_mouse_down(self, event):
        # Converter coordenadas de tela para PSX
        self.start_x = event.x / self.zoom
        self.start_y = event.y / self.zoom
        self.drawing = True
        self._last_event_x = event.x
        self._last_event_y = event.y
        
        # Preview inicial (ponto único ainda não tem direção definida,
        # então mostramos apenas a "cerda" central)
        self.temp_lines = []
        color_hex = '#%02X%02X%02X' % self.current_color
        line_id = self.canvas.create_line(
            event.x, event.y, event.x, event.y,
            fill=color_hex, width=2
        )
        self.temp_lines.append(line_id)
    
    def _update_brush_preview(self, ex, ey):
        """Redesenha as linhas de preview do pincel até a posição (ex, ey) da tela."""
        end_x = ex / self.zoom
        end_y = ey / self.zoom
        
        brush_lines = self._compute_brush_lines(
            self.start_x, self.start_y, end_x, end_y
        )
        
        color_hex = '#%02X%02X%02X' % self.current_color
        
        # Remover linhas de preview antigas
        for lid in self.temp_lines:
            self.canvas.delete(lid)
        self.temp_lines = []
        
        # Criar uma linha de preview para cada "cerda" do pincel
        for (bx1, by1, bx2, by2) in brush_lines:
            lid = self.canvas.create_line(
                bx1 * self.zoom, by1 * self.zoom,
                bx2 * self.zoom, by2 * self.zoom,
                fill=color_hex, width=2
            )
            self.temp_lines.append(lid)
    
    def _on_mouse_move(self, event):
        if not self.drawing:
            return
        self._last_event_x = event.x
        self._last_event_y = event.y
        self._update_brush_preview(event.x, event.y)
    
    def _on_mouse_up(self, event):
        if not self.drawing:
            return
        
        self.drawing = False
        
        x1 = self.start_x
        y1 = self.start_y
        x2 = event.x / self.zoom
        y2 = event.y / self.zoom
        
        # Limpar preview
        for lid in self.temp_lines:
            self.canvas.delete(lid)
        self.temp_lines = []
        
        # Ignorar traços muito pequenos
        if abs(x2-x1) < 2 and abs(y2-y1) < 2:
            return
        
        # Gerar uma VectorLine para cada "cerda" do pincel
        brush_lines = self._compute_brush_lines(x1, y1, x2, y2)
        for (bx1, by1, bx2, by2) in brush_lines:
            line = VectorLine(bx1, by1, bx2, by2,
                              color=self.current_color,
                              color2=self.current_color2,
                              style=self.current_style,
                              semi=self.current_semi)
            self.project.add_line(line)
        
        self._redraw()
        self._update_list()
        n = len(brush_lines)
        self.status.config(
            text=f"Adicionado(s) {n} linha(s) do pincel: "
                 f"({int(x1)},{int(y1)}) -> ({int(x2)},{int(y2)})"
        )
    
    def _redraw(self):
        self.canvas.delete('all')
        
        # Desenhar grid (a cada 16 pixels)
        for x in range(0, 321, 16):
            self.canvas.create_line(x*self.zoom, 0, x*self.zoom, 240*self.zoom,
                                     fill='#202020')
        for y in range(0, 241, 16):
            self.canvas.create_line(0, y*self.zoom, 320*self.zoom, y*self.zoom,
                                     fill='#202020')
        
        # Desenhar linhas
        for i, line in enumerate(self.project.lines):
            color = '#%02X%02X%02X' % line.color
            width = 3 if i == self.selected_line else 2
            
            if line.style == 'gouraud':
                # Linha com gradiente (simular com várias linhas curtas)
                self._draw_gouraud_line(line, width)
            else:
                self.canvas.create_line(
                    line.x1 * self.zoom, line.y1 * self.zoom,
                    line.x2 * self.zoom, line.y2 * self.zoom,
                    fill=color, width=width
                )
    
    def _draw_gouraud_line(self, line, width):
        """Desenha uma linha com gradiente (simulação)"""
        steps = 20
        for i in range(steps):
            t1 = i / steps
            t2 = (i + 1) / steps
            
            x1 = line.x1 + (line.x2 - line.x1) * t1
            y1 = line.y1 + (line.y2 - line.y1) * t1
            x2 = line.x1 + (line.x2 - line.x1) * t2
            y2 = line.y1 + (line.y2 - line.y1) * t2
            
            r = int(line.color[0] + (line.color2[0] - line.color[0]) * t1)
            g = int(line.color[1] + (line.color2[1] - line.color[1]) * t1)
            b = int(line.color[2] + (line.color2[2] - line.color[2]) * t1)
            
            self.canvas.create_line(
                x1 * self.zoom, y1 * self.zoom,
                x2 * self.zoom, y2 * self.zoom,
                fill='#%02X%02X%02X' % (r, g, b), width=width
            )
    
    def _update_list(self):
        self.line_listbox.delete(0, tk.END)
        for i, line in enumerate(self.project.lines):
            x1, y1 = int(line.x1), int(line.y1)
            x2, y2 = int(line.x2), int(line.y2)
            style = "G" if line.style == 'gouraud' else "M"
            semi = "S" if line.semi else "O"
            self.line_listbox.insert(tk.END, 
                f"[{i}] {style}{semi} ({x1},{y1})->({x2},{y2})")
    
    def _on_line_select(self, event):
        sel = self.line_listbox.curselection()
        if sel:
            self.selected_line = sel[0]
            self._redraw()
    
    def _remove_selected(self):
        sel = self.line_listbox.curselection()
        if sel:
            self.project.remove_line(sel[0])
            self.selected_line = -1
            self._redraw()
            self._update_list()
    
    def _clear(self):
        if messagebox.askyesno("Confirmar", "Limpar todo o projeto?"):
            self.project.clear()
            self.selected_line = -1
            self._redraw()
            self._update_list()
    
    def _generate(self):
        if not self.project.lines:
            messagebox.showwarning("Aviso", "Nenhuma linha para gerar")
            return
        
        filename = filedialog.asksaveasfilename(
            defaultextension=".asm",
            filetypes=[("Assembly", "*.asm"), ("Todos", "*.*")]
        )
        
        if not filename:
            return
        
        gen = ASMGenerator(self.project)
        asm = gen.generate(method='polyline')
        
        with open(filename, 'w') as f:
            f.write(asm)
        
        messagebox.showinfo("Sucesso", f"Gerado: {filename}")
        self.status.config(text=f"Gerado: {filename}")
    
    def _save_project(self):
        filename = filedialog.asksaveasfilename(
            defaultextension=".json",
            filetypes=[("Projeto", "*.json"), ("Todos", "*.*")]
        )
        
        if not filename:
            return
        
        data = {
            'name': self.project.name,
            'lines': []
        }
        
        for line in self.project.lines:
            data['lines'].append({
                'x1': line.x1, 'y1': line.y1,
                'x2': line.x2, 'y2': line.y2,
                'color': list(line.color),
                'color2': list(line.color2),
                'style': line.style,
                'semi': line.semi
            })
        
        with open(filename, 'w') as f:
            json.dump(data, f, indent=2)
        
        self.status.config(text=f"Projeto salvo: {filename}")
    
    def _load_project(self):
        filename = filedialog.askopenfilename(
            filetypes=[("Projeto", "*.json"), ("Todos", "*.*")]
        )
        
        if not filename:
            return
        
        with open(filename, 'r') as f:
            data = json.load(f)
        
        self.project.clear()
        self.project.name = data.get('name', 'untitled')
        
        for l in data['lines']:
            line = VectorLine(
                l['x1'], l['y1'], l['x2'], l['y2'],
                color=tuple(l['color']),
                color2=tuple(l['color2']),
                style=l['style'],
                semi=l['semi']
            )
            self.project.add_line(line)
        
        self._redraw()
        self._update_list()
        self.status.config(text=f"Projeto carregado: {filename}")


# ============================================================
# Main
# ============================================================
if __name__ == '__main__':
    root = tk.Tk()
    app = VectorEditor(root)
    root.mainloop()