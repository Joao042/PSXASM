const Triangulator = {
    triangulate: function(vertices) {
        if (vertices.length < 3) return [];
        if (vertices.length === 3) return [[0, 1, 2]];
        if (vertices.length === 4) {
            // PS1 draws quads in Z-order. The generator will handle the 4 vertices logic directly.
            // Returning 'quad' tells the generator to use command 0x28 or 0x38.
            return 'quad';
        }
        
        let indices = [];
        for (let i = 0; i < vertices.length; i++) indices.push(i);
        
        let triangles = [];
        let n = indices.length;
        
        // Verifica se é anti-horário
        let area = 0;
        for (let i = 0; i < n; i++) {
            let j = (i + 1) % n;
            area += vertices[indices[i]].x * vertices[indices[j]].y;
            area -= vertices[indices[j]].x * vertices[indices[i]].y;
        }
        
        // Garante ordem correta para o algoritmo de ear clipping
        if (area < 0) {
            indices.reverse();
        }
        
        let count = 2 * n;
        for (let m = n, v = n - 1; n > 2; ) {
            if (count-- <= 0) {
                // Falha de segurança para polígonos degenerados ou complexos auto-intersectantes
                break;
            }
            let u = v; if (n <= u) u = 0;
            v = u + 1; if (n <= v) v = 0;
            let w = v + 1; if (n <= w) w = 0;
            
            if (this.snip(vertices, u, v, w, n, indices)) {
                let a = indices[u];
                let b = indices[v];
                let c = indices[w];
                triangles.push([a, b, c]);
                indices.splice(v, 1);
                n--;
                count = 2 * n;
            }
        }
        return triangles;
    },
    
    snip: function(vertices, u, v, w, n, indices) {
        let Ax = vertices[indices[u]].x;
        let Ay = vertices[indices[u]].y;
        let Bx = vertices[indices[v]].x;
        let By = vertices[indices[v]].y;
        let Cx = vertices[indices[w]].x;
        let Cy = vertices[indices[w]].y;
        
        if ( (((Bx - Ax)*(Cy - Ay)) - ((By - Ay)*(Cx - Ax))) < 0.0000000001 ) return false;
        
        for (let p = 0; p < n; p++) {
            if ( (p == u) || (p == v) || (p == w) ) continue;
            let Px = vertices[indices[p]].x;
            let Py = vertices[indices[p]].y;
            if (this.insideTriangle(Ax, Ay, Bx, By, Cx, Cy, Px, Py)) return false;
        }
        return true;
    },
    
    insideTriangle: function(Ax, Ay, Bx, By, Cx, Cy, Px, Py) {
        let ax = Cx - Bx, ay = Cy - By;
        let bx = Ax - Cx, by = Ay - Cy;
        let cx = Bx - Ax, cy = By - Ay;
        let apx = Px - Ax, apy = Py - Ay;
        let bpx = Px - Bx, bpy = Py - By;
        let cpx = Px - Cx, cpy = Py - Cy;
        let aCROSSbp = ax*bpy - ay*bpx;
        let cCROSSap = cx*apy - cy*apx;
        let bCROSScp = bx*cpy - by*cpx;
        return ((aCROSSbp >= 0.0) && (bCROSScp >= 0.0) && (cCROSSap >= 0.0));
    }
};
