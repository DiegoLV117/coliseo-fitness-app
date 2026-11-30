package com.coliseo.gym.config;

import com.coliseo.gym.model.*;
import com.coliseo.gym.repository.*;
import com.coliseo.gym.service.Membresias;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;

/**
 * Carga datos de ejemplo la primera vez que se arranca la API.
 * Todas las fechas son relativas a "hoy", así que los días restantes siempre se ven coherentes.
 *
 *   Administrador: admin@coliseo.com  / admin123
 *   Clientes:      carlos@coliseo.com / 123456   (activa)
 *                  ana@coliseo.com    / 123456   (por vencer)
 *                  jorge@coliseo.com  / 123456   (vencida)
 *                  maria@coliseo.com  / 123456   (activa)
 *                  pedro@coliseo.com  / 123456   (sin membresía)
 */
@Component
public class DataInitializer implements CommandLineRunner {

    private final EjercicioRepository ejercicios;
    private final UsuarioRepository usuarios;
    private final RutinaRepository rutinas;
    private final EntrenamientoRepository entrenamientos;
    private final MedidaCorporalRepository medidas;
    private final PagoRepository pagos;
    private final AsistenciaRepository asistencias;
    private final PasswordEncoder encoder;

    public DataInitializer(EjercicioRepository ejercicios, UsuarioRepository usuarios, RutinaRepository rutinas,
                           EntrenamientoRepository entrenamientos, MedidaCorporalRepository medidas,
                           PagoRepository pagos, AsistenciaRepository asistencias, PasswordEncoder encoder) {
        this.ejercicios = ejercicios;
        this.usuarios = usuarios;
        this.rutinas = rutinas;
        this.entrenamientos = entrenamientos;
        this.medidas = medidas;
        this.pagos = pagos;
        this.asistencias = asistencias;
        this.encoder = encoder;
    }

    @Override
    @Transactional
    public void run(String... args) {
        if (ejercicios.count() == 0) sembrarEjercicios();
        if (usuarios.count() == 0) sembrarUsuarios();
    }

    // ------------------------------------------------------------------ ejercicios
    private void sembrarEjercicios() {
        ej("Press de banca", "Pecho", "Acostado en el banco, baja la barra controladamente hasta rozar el pecho y empuja hacia arriba hasta extender los brazos. Mantén los omóplatos juntos y los pies firmes en el suelo.", "Pectoral mayor, deltoides anterior, tríceps", "Barra", 4, 10);
        ej("Aperturas con mancuernas", "Pecho", "Con una mancuerna en cada mano, abre los brazos en arco hasta sentir el estiramiento del pecho y vuelve a juntarlas arriba.", "Pectoral mayor, deltoides anterior", "Mancuernas", 3, 12);
        ej("Jalón al pecho", "Espalda", "Sentado en la polea, jala la barra hacia la parte alta del pecho llevando los codos hacia abajo y atrás.", "Dorsal ancho, bíceps, romboides", "Polea", 4, 10);
        ej("Remo con barra", "Espalda", "Inclina el torso con la espalda recta y lleva la barra hacia el abdomen, apretando los omóplatos al final.", "Dorsal ancho, trapecio, bíceps", "Barra", 4, 8);
        ej("Sentadilla", "Piernas", "Con la barra sobre la espalda alta, baja flexionando cadera y rodillas hasta romper el paralelo y sube empujando el suelo.", "Cuádriceps, glúteos, isquiotibiales", "Barra", 4, 8);
        ej("Prensa de piernas", "Piernas", "Empuja la plataforma con los pies a la anchura de los hombros sin bloquear las rodillas al extender.", "Cuádriceps, glúteos", "Máquina", 4, 12);
        ej("Curl de bíceps", "Bíceps", "De pie, flexiona los codos llevando las mancuernas hacia los hombros sin balancear el cuerpo.", "Bíceps braquial, braquial anterior", "Mancuernas", 3, 12);
        ej("Curl martillo", "Bíceps", "Con agarre neutro (palmas enfrentadas), flexiona los codos alternando los brazos.", "Braquiorradial, bíceps", "Mancuernas", 3, 12);
        ej("Press militar", "Hombros", "De pie o sentado, empuja la barra desde los hombros hasta extender los brazos sobre la cabeza.", "Deltoides, tríceps, trapecio", "Barra", 4, 10);
        ej("Elevaciones laterales", "Hombros", "Con una mancuerna en cada mano, eleva los brazos hacia los lados hasta la altura de los hombros.", "Deltoides lateral", "Mancuernas", 3, 15);
        ej("Extensión de tríceps", "Tríceps", "En la polea alta, extiende los codos hacia abajo manteniendo los brazos pegados al cuerpo.", "Tríceps braquial", "Polea", 3, 12);
        ej("Fondos en paralelas", "Tríceps", "Sostenido en las paralelas, baja flexionando los codos y empuja hasta extender los brazos.", "Tríceps, pectoral inferior, deltoides anterior", "Peso corporal", 3, 10);
    }

    private void ej(String nombre, String grupo, String desc, String musculos, String equipo, int series, int reps) {
        Ejercicio e = new Ejercicio();
        e.setNombre(nombre);
        e.setGrupoMuscular(grupo);
        e.setDescripcion(desc);
        e.setMusculos(musculos);
        e.setEquipamiento(equipo);
        e.setSeriesSugeridas(series);
        e.setRepeticionesSugeridas(reps);
        ejercicios.save(e);
    }

    // ------------------------------------------------------------------ usuarios
    private void sembrarUsuarios() {
        LocalDate hoy = LocalDate.now();

        usuario("Administrador Coliseo", "admin@coliseo.com", "admin123", Rol.ADMIN, "6141000000", null, null, null, null);

        Usuario carlos = usuario("Carlos Ramírez", "carlos@coliseo.com", "123456", Rol.CLIENTE, "6141234567", "Luis Mendoza", 26, 78.0, 178.0);
        Usuario ana = usuario("Ana Torres", "ana@coliseo.com", "123456", Rol.CLIENTE, "6142345678", "Luis Mendoza", 29, 62.0, 165.0);
        Usuario jorge = usuario("Jorge Díaz", "jorge@coliseo.com", "123456", Rol.CLIENTE, "6143456789", "Marco Reyes", 34, 90.0, 180.0);
        Usuario maria = usuario("María López", "maria@coliseo.com", "123456", Rol.CLIENTE, "6144567890", "Marco Reyes", 23, 58.0, 160.0);
        usuario("Pedro Sánchez", "pedro@coliseo.com", "123456", Rol.CLIENTE, "6145678901", null, 31, 84.0, 175.0);

        // Membresías: se define el último día cubierto y se generan 3 meses de pagos hacia atrás
        membresia(carlos, hoy.plusDays(12), 3);
        membresia(ana, hoy.plusDays(3), 2);
        membresia(jorge, hoy.minusDays(4), 2);
        membresia(maria, hoy.plusDays(22), 1);

        // Asistencias
        asistir(carlos, 1, 2, 3, 4, 5, 9, 10, 12, 14);
        asistir(ana, 1, 3, 6, 8);
        asistir(jorge, 12, 15, 20);
        asistir(maria, 2, 4);

        // Rutina semanal de Carlos (1 = lunes ... 5 = viernes)
        Rutina rutina = new Rutina();
        rutina.setUsuario(carlos);
        rutina.setNombre("Hipertrofia 5 días");
        dia(rutina, 1, "Press de banca", "Aperturas con mancuernas", "Extensión de tríceps", "Fondos en paralelas");
        dia(rutina, 2, "Jalón al pecho", "Remo con barra", "Curl de bíceps", "Curl martillo");
        dia(rutina, 3, "Sentadilla", "Prensa de piernas");
        dia(rutina, 4, "Press militar", "Elevaciones laterales");
        dia(rutina, 5, "Press de banca", "Remo con barra", "Sentadilla");
        rutinas.save(rutina);

        Rutina rutinaAna = new Rutina();
        rutinaAna.setUsuario(ana);
        rutinaAna.setNombre("Tonificación");
        dia(rutinaAna, 1, "Sentadilla", "Prensa de piernas");
        dia(rutinaAna, 3, "Jalón al pecho", "Curl de bíceps");
        dia(rutinaAna, 5, "Press militar", "Elevaciones laterales");
        rutinas.save(rutinaAna);

        // Progreso de Carlos: peso corporal y cargas del press de banca
        double[] pesos = {80.5, 80.1, 79.8, 79.5, 79.0, 78.8, 78.4, 78.0};
        for (int i = 0; i < pesos.length; i++) {
            MedidaCorporal m = new MedidaCorporal();
            m.setUsuario(carlos);
            m.setFecha(hoy.minusDays((pesos.length - 1 - i) * 7L));
            m.setPeso(pesos[i]);
            medidas.save(m);
        }
        double[] cargas = {40, 42.5, 45, 47.5, 50, 52.5};
        for (int i = 0; i < cargas.length; i++) {
            Entrenamiento e = new Entrenamiento();
            e.setUsuario(carlos);
            e.setRutina(rutina);
            e.setFecha(hoy.minusDays((cargas.length - i) * 5L).atTime(18, 30));
            e.setDuracionMin(60);
            Ejercicio press = ejercicios.findByNombre("Press de banca").orElseThrow();
            int[] reps = {12, 10, 8, 8};
            for (int s = 0; s < reps.length; s++) e.agregarSerie(press, s + 1, reps[s], cargas[i]);
            entrenamientos.save(e);
        }
    }

    private Usuario usuario(String nombre, String email, String pass, Rol rol, String tel, String entrenador,
                            Integer edad, Double peso, Double altura) {
        Usuario u = new Usuario();
        u.setNombre(nombre);
        u.setEmail(email);
        u.setPassword(encoder.encode(pass));
        u.setRol(rol);
        u.setTelefono(tel);
        u.setEntrenador(entrenador);
        u.setEdad(edad);
        u.setPeso(peso);
        u.setAltura(altura);
        return usuarios.save(u);
    }

    /** Deja la membresía terminando en "fin" y crea un pago por cada mes (el más reciente es el vigente). */
    private void membresia(Usuario u, LocalDate fin, int meses) {
        u.setMembresiaFin(fin);
        u.setMembresiaInicio(fin.minusDays(Membresias.DURACION_DIAS));
        usuarios.save(u);
        for (int i = 0; i < meses; i++) {
            LocalDate periodoFin = fin.minusDays((long) Membresias.DURACION_DIAS * i);
            LocalDate periodoInicio = periodoFin.minusDays(Membresias.DURACION_DIAS);
            Pago p = new Pago();
            p.setUsuario(u);
            p.setMonto(Membresias.PRECIO_MENSUAL);
            p.setMetodo(i % 2 == 0 ? "Efectivo" : "Tarjeta");
            p.setFecha(periodoInicio);
            p.setPeriodoInicio(periodoInicio);
            p.setPeriodoFin(periodoFin);
            pagos.save(p);
        }
    }

    /** Registra asistencias "hace N días". */
    private void asistir(Usuario u, int... haceDias) {
        for (int n : haceDias) {
            Asistencia a = new Asistencia();
            a.setUsuario(u);
            a.setFecha(LocalDate.now().minusDays(n));
            a.setHora(LocalTime.of(17 + (n % 3), 0));
            asistencias.save(a);
        }
    }

    private void dia(Rutina r, int dia, String... nombres) {
        for (String n : nombres) {
            r.agregar(ejercicios.findByNombre(n).orElseThrow(), dia, null, null);
        }
    }
}
