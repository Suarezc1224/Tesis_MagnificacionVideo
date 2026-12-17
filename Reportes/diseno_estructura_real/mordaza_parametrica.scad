// Prototipo geométrico - mm. Ajustar el canal con muestra y cupón antes de imprimir.
// Sin capacidad de carga ni rigidez verificadas. No es un modelo estructural.
$fn = 128;
pieza = "pareja"; // "izquierda", "derecha", "ensamblada", "pareja"
columna = "tubo"; // "tubo", "madera" (escoba), "madera_rectangular" (boceto anterior)
d_canal = 23.6; // Referencia para conduit Pacífico/Kubiec de Ø≈23.4; comprobar muestras
d_madera = 0; // Definir canal según palo medido antes de seleccionar "madera"
madera_x = 4.2; // Hueco inicial para listón 4 en dirección de movimiento x
madera_y = 15.2;
separacion = 1;
ancho = 70;
alto = 30;
paso_m5 = 5.5;
paso_m6 = 6.5;
eps = 0.05;
assert(separacion>0 && separacion<4);
assert(d_canal>0 && d_canal<35);
assert(columna=="tubo" || columna=="madera" || columna=="madera_rectangular");
if(columna=="madera") assert(d_madera>0 && d_madera<35,"Medir palo y definir d_madera; revisar paso del piso");

module cuerpo() {
    difference() {
        union() {
            translate([-35,-35,0]) cube([(ancho-separacion)/2,70,alto]);
            translate([separacion/2,-35,0]) cube([(ancho-separacion)/2,70,alto]);
        }
        if (columna=="tubo")
            translate([0,0,-eps]) cylinder(d=d_canal,h=alto+2*eps);
        else if (columna=="madera")
            translate([0,0,-eps]) cylinder(d=d_madera,h=alto+2*eps);
        else
            translate([-madera_x/2,-madera_y/2,-eps]) cube([madera_x,madera_y,alto+2*eps]);
        for (x=[-25,25])
            translate([x,0,-eps]) cylinder(d=paso_m5,h=alto+2*eps);
        for (y=[-25,25])
            translate([0,y,15]) rotate([0,90,0]) cylinder(d=paso_m6,h=ancho+2*eps,center=true);
    }
}
module mitad(lado) {
    intersection() {
        cuerpo();
        if(lado<0) translate([-35-eps,-35-eps,-eps]) cube([35+eps,70+2*eps,alto+2*eps]);
        else translate([0,-35-eps,-eps]) cube([35+eps,70+2*eps,alto+2*eps]);
    }
}
if(pieza=="izquierda") mitad(-1);
else if(pieza=="derecha") mitad(1);
else if(pieza=="ensamblada") cuerpo();
else if(pieza=="pareja") {
    translate([-5,0,0]) mitad(-1);
    translate([5,0,0]) mitad(1);
} else assert(false,"pieza no reconocida");
