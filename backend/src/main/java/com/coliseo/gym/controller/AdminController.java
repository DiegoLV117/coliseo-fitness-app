package com.coliseo.gym.controller;

import com.coliseo.gym.dto.Dtos.*;
import com.coliseo.gym.dto.Mapper;
import com.coliseo.gym.model.*;
import com.coliseo.gym.repository.*;
import com.coliseo.gym.service.Membresias;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDate;
import java.util.List;

/** Panel del administrador (solo rol ADMIN, ver SecurityConfig). */
@RestController
@RequestMapping("/api/admin")
@Transactional
public class AdminController {

    private static final String PASSWORD_INICIAL = "123456";

    private final UsuarioRepository usuarios;
    private final PagoRepository pagos;
    private final AsistenciaRepository asistencias;
    private final RutinaRepository rutinas;
    private final EjercicioRepository ejercicios;
    private final PasswordEncoder encoder;

    public AdminController(UsuarioRepository usuarios, PagoRepository pagos, AsistenciaRepository asistencias,
                           RutinaRepository rutinas, EjercicioRepository ejercicios, PasswordEncoder encoder) {
        this.usuarios = usuarios;
        this.pagos = pagos;
        this.asistencias = asistencias;
        this.rutinas = rutinas;
        this.ejercicios = ejercicios;
        this.encoder = encoder;
    }

    /** Tarjetas de resumen: clientes activos, por vencer, vencidos e ingresos del mes. */
    @GetMapping("/resumen")
    public AdminResumenDto resumen() {
        List<Usuario> clientes = usuarios.findByRolOrderByNombreAsc(Rol.CLIENTE);
        long activos = clientes.stream().filter(c -> Membresias.estado(c).equals(Membresias.ACTIVA)).count();
        long porVencer = clientes.stream().filter(c -> Membresias.estado(c).equals(Membresias.POR_VENCER)).count();
        long vencidas = clientes.stream().filter(c -> Membresias.estado(c).equals(Membresias.VENCIDA)).count();
        LocalDate hoy = LocalDate.now();
        double ingresos = pagos.totalEntre(hoy.withDayOfMonth(1), hoy.withDayOfMonth(hoy.lengthOfMonth()));
        return new AdminResumenDto(activos, porVencer, vencidas, ingresos);
    }

    /** GET /api/admin/clientes?estado=ACTIVA|POR_VENCER|VENCIDA&q=texto */
    @GetMapping("/clientes")
    public List<ClienteResumenDto> clientes(@RequestParam(required = false) String estado,
                                            @RequestParam(required = false) String q) {
        return usuarios.findByRolOrderByNombreAsc(Rol.CLIENTE).stream()
                .filter(c -> estado == null || estado.isBlank() || estado.equalsIgnoreCase("TODOS")
                        || Membresias.estado(c).equalsIgnoreCase(estado))
                .filter(c -> q == null || q.isBlank() || c.getNombre().toLowerCase().contains(q.toLowerCase())
                        || c.getEmail().toLowerCase().contains(q.toLowerCase()))
                .map(Mapper::resumen)
                .toList();
    }

    @PostMapping("/clientes")
    @ResponseStatus(HttpStatus.CREATED)
    public ClienteResumenDto crearCliente(@Valid @RequestBody ClienteRequest req) {
        String email = req.email().trim().toLowerCase();
        if (usuarios.existsByEmail(email)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Ese correo ya está registrado");
        }
        Usuario c = new Usuario();
        c.setNombre(req.nombre().trim());
        c.setEmail(email);
        c.setTelefono(req.telefono());
        c.setEntrenador(req.entrenador());
        c.setRol(Rol.CLIENTE);
        String pass = req.password() != null && req.password().length() >= 6 ? req.password() : PASSWORD_INICIAL;
        c.setPassword(encoder.encode(pass));
        return Mapper.resumen(usuarios.save(c));
    }

    @GetMapping("/clientes/{id}")
    public ClienteDetalleDto detalle(@PathVariable Long id) {
        return armarDetalle(buscarCliente(id));
    }

    /** Registra un pago y renueva la membresía 30 días. */
    @PostMapping("/clientes/{id}/pagos")
    @ResponseStatus(HttpStatus.CREATED)
    public ClienteDetalleDto registrarPago(@PathVariable Long id, @Valid @RequestBody PagoRequest req) {
        Usuario c = buscarCliente(id);
        LocalDate inicioPeriodo = Membresias.renovar(c);
        usuarios.save(c);

        Pago p = new Pago();
        p.setUsuario(c);
        p.setMonto(req.monto());
        p.setMetodo(req.metodo());
        p.setFecha(LocalDate.now());
        p.setPeriodoInicio(inicioPeriodo);
        p.setPeriodoFin(c.getMembresiaFin());
        pagos.save(p);
        return armarDetalle(c);
    }

    /** Asigna (o reemplaza) la rutina semanal del cliente. */
    @PutMapping("/clientes/{id}/rutina")
    public ClienteDetalleDto asignarRutina(@PathVariable Long id, @Valid @RequestBody RutinaRequest req) {
        Usuario c = buscarCliente(id);
        // Se reutiliza la misma rutina para conservar el historial de entrenamientos que la referencian
        Rutina r = rutinas.findFirstByUsuarioIdOrderByIdAsc(c.getId()).orElseGet(() -> {
            Rutina nueva = new Rutina();
            nueva.setUsuario(c);
            return nueva;
        });
        r.setNombre(req.nombre().trim());
        r.getItems().clear();
        for (ItemRequest it : req.items()) {
            Ejercicio ej = ejercicios.findById(it.ejercicioId()).orElseThrow(() ->
                    new ResponseStatusException(HttpStatus.NOT_FOUND, "Ejercicio no encontrado: " + it.ejercicioId()));
            r.agregar(ej, it.dia(), it.series(), it.repeticiones());
        }
        rutinas.save(r);
        return armarDetalle(c);
    }

    // ---------- helpers ----------
    private Usuario buscarCliente(Long id) {
        return usuarios.findByIdAndRol(id, Rol.CLIENTE)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Cliente no encontrado"));
    }

    private ClienteDetalleDto armarDetalle(Usuario c) {
        RutinaDto rutina = Mapper.rutina(rutinas.findFirstByUsuarioIdOrderByIdAsc(c.getId()).orElse(null));
        List<AsistenciaDto> visitas = asistencias.findByUsuarioIdOrderByFechaDescHoraDesc(c.getId())
                .stream().limit(10).map(Mapper::asistencia).toList();
        List<PagoDto> historial = pagos.findByUsuarioIdOrderByFechaDescIdDesc(c.getId())
                .stream().limit(10).map(Mapper::pago).toList();
        return new ClienteDetalleDto(Mapper.usuario(c), rutina, visitas, historial);
    }
}
