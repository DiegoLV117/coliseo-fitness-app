package com.coliseo.gym.controller;

import com.coliseo.gym.dto.Dtos.*;
import com.coliseo.gym.dto.Mapper;
import com.coliseo.gym.model.Asistencia;
import com.coliseo.gym.model.Usuario;
import com.coliseo.gym.repository.AsistenciaRepository;
import com.coliseo.gym.repository.PagoRepository;
import com.coliseo.gym.repository.RutinaRepository;
import com.coliseo.gym.repository.UsuarioRepository;
import com.coliseo.gym.security.CurrentUser;
import com.coliseo.gym.service.AsistenciaService;
import com.coliseo.gym.service.Membresias;
import org.springframework.http.HttpStatus;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;

/** Todo lo que ve el cliente sobre sí mismo: perfil, membresía, rutina, pagos y asistencia. */
@RestController
@RequestMapping("/api/me")
@Transactional
public class MeController {

    private final CurrentUser currentUser;
    private final UsuarioRepository usuarios;
    private final RutinaRepository rutinas;
    private final PagoRepository pagos;
    private final AsistenciaRepository asistencias;
    private final AsistenciaService asistenciaService;

    public MeController(CurrentUser currentUser, UsuarioRepository usuarios, RutinaRepository rutinas,
                        PagoRepository pagos, AsistenciaRepository asistencias,
                        AsistenciaService asistenciaService) {
        this.currentUser = currentUser;
        this.usuarios = usuarios;
        this.rutinas = rutinas;
        this.pagos = pagos;
        this.asistencias = asistencias;
        this.asistenciaService = asistenciaService;
    }

    @GetMapping
    public UsuarioDto perfil() {
        return Mapper.usuario(currentUser.get());
    }

    /** Actualización parcial: solo se modifican los campos que llegan con valor. */
    @PutMapping
    public UsuarioDto actualizar(@RequestBody PerfilRequest req) {
        Usuario u = currentUser.get();
        if (req.nombre() != null && !req.nombre().isBlank()) u.setNombre(req.nombre().trim());
        if (req.telefono() != null) u.setTelefono(req.telefono().trim());
        if (req.edad() != null) u.setEdad(req.edad());
        if (req.peso() != null) u.setPeso(req.peso());
        if (req.altura() != null) u.setAltura(req.altura());
        if (req.notificaciones() != null) u.setNotificaciones(req.notificaciones());
        return Mapper.usuario(usuarios.save(u));
    }

    /** Pantalla de inicio: membresía, ejercicios de hoy, asistencia y avisos. */
    @GetMapping("/inicio")
    public InicioDto inicio() {
        Usuario u = currentUser.get();
        int hoy = LocalDate.now().getDayOfWeek().getValue();
        List<ItemDto> ejerciciosHoy = rutinas.findFirstByUsuarioIdOrderByIdAsc(u.getId())
                .map(r -> r.getItems().stream().filter(i -> i.getDia() == hoy).map(Mapper::item).toList())
                .orElse(List.of());

        List<String> avisos = new ArrayList<>();
        if (u.isNotificaciones()) {
            long dias = Membresias.diasRestantes(u);
            switch (Membresias.estado(u)) {
                case Membresias.POR_VENCER -> avisos.add(dias == 0
                        ? "Tu membresía vence hoy. Renueva en recepción."
                        : "Tu membresía vence en " + dias + (dias == 1 ? " día" : " días") + ".");
                case Membresias.VENCIDA -> avisos.add("Tu membresía está vencida. Renueva para seguir entrenando.");
                case Membresias.SIN_PLAN -> avisos.add("Aún no tienes una membresía activa. Acércate a recepción.");
                default -> { }
            }
        }
        return new InicioDto(u.getNombre(), Membresias.dto(u), ejerciciosHoy,
                asistenciaService.resumen(u.getId()), avisos);
    }

    @GetMapping("/rutina")
    public RutinaDto rutina() {
        Usuario u = currentUser.get();
        return Mapper.rutina(rutinas.findFirstByUsuarioIdOrderByIdAsc(u.getId()).orElse(null));
    }

    @GetMapping("/pagos")
    public List<PagoDto> pagos() {
        return pagos.findByUsuarioIdOrderByFechaDescIdDesc(currentUser.get().getId())
                .stream().map(Mapper::pago).toList();
    }

    @GetMapping("/asistencias")
    public List<AsistenciaDto> historialAsistencias() {
        return asistencias.findByUsuarioIdOrderByFechaDescHoraDesc(currentUser.get().getId())
                .stream().limit(60).map(Mapper::asistencia).toList();
    }

    /** Check-in: registra la asistencia de hoy (una por día). Requiere membresía vigente. */
    @PostMapping("/asistencias")
    @ResponseStatus(HttpStatus.CREATED)
    public AsistenciaResumenDto registrarAsistencia() {
        Usuario u = currentUser.get();
        String estado = Membresias.estado(u);
        if (estado.equals(Membresias.VENCIDA) || estado.equals(Membresias.SIN_PLAN)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN,
                    "Tu membresía no está vigente. Renueva en recepción para registrar tu asistencia.");
        }
        LocalDate hoy = LocalDate.now();
        if (asistencias.existsByUsuarioIdAndFecha(u.getId(), hoy)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Ya registraste tu asistencia de hoy");
        }
        Asistencia a = new Asistencia();
        a.setUsuario(u);
        a.setFecha(hoy);
        a.setHora(LocalTime.now().withNano(0));
        asistencias.save(a);
        return asistenciaService.resumen(u.getId());
    }
}
