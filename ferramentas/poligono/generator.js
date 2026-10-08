const PSXAsmGenerator = {
    generate: function(polygons, originCenter, resW, resH) {
        let asm = [];
        asm.push("; =================================================");
        asm.push("; PSX Polygon Rendering Code (GP0 Packets)");
        asm.push("; Gerado por PSX Polygon Editor");
        asm.push("; =================================================");
        asm.push("");
        
        let cx = originCenter ? Math.floor(resW / 2) : 0;
        let cy = originCenter ? Math.floor(resH / 2) : 0;
        
        asm.push("\t; Endereço base do registrador GP0 (0x1F801810)");
        asm.push("\tlui $t0, 0x1F80\n");
        
        polygons.forEach((poly, index) => {
            if (poly.vertices.length < 3) return;
            
            let idText = poly.name ? poly.name : `Poligono_${index}`;
            asm.push(`\t; --- ${idText} ---`);
            
            if (poly.vertices.length === 3) {
                this.generateTriAsm(asm, poly, [0, 1, 2], cx, cy);
            } else if (poly.vertices.length === 4) {
                this.generateQuadAsm(asm, poly, cx, cy);
            } else {
                let tris = Triangulator.triangulate(poly.vertices);
                tris.forEach((tri, tIdx) => {
                    asm.push(`\t; Triângulo ${tIdx+1} da decomposição de ${idText}`);
                    this.generateTriAsm(asm, poly, tri, cx, cy);
                });
            }
            asm.push("");
        });
        
        return asm.join("\n");
    },
    
    formatColor: function(hex) {
        if (!hex) hex = "#FFFFFF";
        let r = parseInt(hex.substr(1,2), 16);
        let g = parseInt(hex.substr(3,2), 16);
        let b = parseInt(hex.substr(5,2), 16);
        // Formato GPU: 0x00BBGGRR
        return `0x00${this.padHex(b)}${this.padHex(g)}${this.padHex(r)}`;
    },
    
    padHex: function(val) {
        return val.toString(16).padStart(2, '0').toUpperCase();
    },
    
    formatCoord: function(x, y, cx, cy) {
        let ax = Math.round(x - cx);
        let ay = Math.round(y - cy);
        
        let hx = (ax < 0 ? 0x10000 + ax : ax) & 0xFFFF;
        let hy = (ay < 0 ? 0x10000 + ay : ay) & 0xFFFF;
        
        let word = ((hy << 16) | hx) >>> 0;
        return `0x${word.toString(16).padStart(8, '0').toUpperCase()}`;
    },
    
    generateTriAsm: function(asm, poly, triIndices, cx, cy) {
        let isGouraud = poly.shading === 'gouraud';
        let cmd = isGouraud ? "30" : "20"; // 0x30 Gouraud, 0x20 Flat
        
        let c0 = this.formatColor(poly.colors[triIndices[0]] || poly.colors[0]);
        c0 = "0x" + cmd + c0.substr(4);
        
        asm.push(`\tli $t1, ${c0} \t; Comando e Cor V0`);
        asm.push(`\tsw $t1, 0x1810($t0)`);
        
        let v0 = this.formatCoord(poly.vertices[triIndices[0]].x, poly.vertices[triIndices[0]].y, cx, cy);
        asm.push(`\tli $t1, ${v0} \t; Coordenadas V0`);
        asm.push(`\tsw $t1, 0x1810($t0)`);
        
        if (isGouraud) {
            let c1 = this.formatColor(poly.colors[triIndices[1]] || poly.colors[0]);
            asm.push(`\tli $t1, ${c1} \t; Cor V1`);
            asm.push(`\tsw $t1, 0x1810($t0)`);
        }
        
        let v1 = this.formatCoord(poly.vertices[triIndices[1]].x, poly.vertices[triIndices[1]].y, cx, cy);
        asm.push(`\tli $t1, ${v1} \t; Coordenadas V1`);
        asm.push(`\tsw $t1, 0x1810($t0)`);

        if (isGouraud) {
            let c2 = this.formatColor(poly.colors[triIndices[2]] || poly.colors[0]);
            asm.push(`\tli $t1, ${c2} \t; Cor V2`);
            asm.push(`\tsw $t1, 0x1810($t0)`);
        }
        
        let v2 = this.formatCoord(poly.vertices[triIndices[2]].x, poly.vertices[triIndices[2]].y, cx, cy);
        asm.push(`\tli $t1, ${v2} \t; Coordenadas V2`);
        asm.push(`\tsw $t1, 0x1810($t0)`);
    },
    
    generateQuadAsm: function(asm, poly, cx, cy) {
        let isGouraud = poly.shading === 'gouraud';
        let cmd = isGouraud ? "38" : "28";
        
        // A GPU do PS1 exige quadriláteros em Z-Order: V0, V1, V3, V2 
        // Assumindo que o usuário desenhou as bordas circularmente 0->1->2->3, 
        // vamos mapear:
        // Top-Left = 0, Top-Right = 1, Bottom-Right = 2, Bottom-Left = 3
        // Ordem GPU GP0: 0, 1, 3, 2
        let zOrder = [0, 1, 3, 2];
        
        let c0 = this.formatColor(poly.colors[zOrder[0]] || poly.colors[0]);
        c0 = "0x" + cmd + c0.substr(4);
        
        asm.push(`\tli $t1, ${c0} \t; Comando e Cor V0`);
        asm.push(`\tsw $t1, 0x1810($t0)`);
        
        let v0 = this.formatCoord(poly.vertices[zOrder[0]].x, poly.vertices[zOrder[0]].y, cx, cy);
        asm.push(`\tli $t1, ${v0} \t; Coordenadas V0`);
        asm.push(`\tsw $t1, 0x1810($t0)`);
        
        if (isGouraud) {
            let c1 = this.formatColor(poly.colors[zOrder[1]] || poly.colors[0]);
            asm.push(`\tli $t1, ${c1} \t; Cor V1`);
            asm.push(`\tsw $t1, 0x1810($t0)`);
        }
        let v1 = this.formatCoord(poly.vertices[zOrder[1]].x, poly.vertices[zOrder[1]].y, cx, cy);
        asm.push(`\tli $t1, ${v1} \t; Coordenadas V1`);
        asm.push(`\tsw $t1, 0x1810($t0)`);

        if (isGouraud) {
            let c2 = this.formatColor(poly.colors[zOrder[2]] || poly.colors[0]);
            asm.push(`\tli $t1, ${c2} \t; Cor V2 (Z-order)`);
            asm.push(`\tsw $t1, 0x1810($t0)`);
        }
        let v2 = this.formatCoord(poly.vertices[zOrder[2]].x, poly.vertices[zOrder[2]].y, cx, cy);
        asm.push(`\tli $t1, ${v2} \t; Coordenadas V2 (Z-order)`);
        asm.push(`\tsw $t1, 0x1810($t0)`);
        
        if (isGouraud) {
            let c3 = this.formatColor(poly.colors[zOrder[3]] || poly.colors[0]);
            asm.push(`\tli $t1, ${c3} \t; Cor V3 (Z-order)`);
            asm.push(`\tsw $t1, 0x1810($t0)`);
        }
        let v3 = this.formatCoord(poly.vertices[zOrder[3]].x, poly.vertices[zOrder[3]].y, cx, cy);
        asm.push(`\tli $t1, ${v3} \t; Coordenadas V3 (Z-order)`);
        asm.push(`\tsw $t1, 0x1810($t0)`);
    }
};
