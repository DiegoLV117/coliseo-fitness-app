package com.coliseo.gym.dto;

import com.coliseo.gym.dto.Dtos.*;
import com.coliseo.gym.model.*;
import com.coliseo.gym.service.Membresias;

import java.util.List;

public final class Mapper {

    private Mapper() {}

    public static UsuarioDto usuario(Usuario u) {
        return new UsuarioDto(u.getId(), u.getNombre(), u.getEmail(), u.getTelefono(), u.getRol().name(),
                u.getEntrenador(), u.getEdad(), u.getPeso(), u.getAltura(), u.isNotificaciones(),
                Membresias.dto(u));
    }

    public static ClienteResumenDto resumen(Usuario u) {
        return new ClienteResumenDto(u.getId(), u.getNombre(), u.getEmail(), u.getTelefono(),
                Membresias.diasRestantes(u), Membresias.estado(u), u.getMembresiaFin());
    }

    public static ItemDto item(RutinaEjercicio re) {
        return new ItemDto(re.getEjercicio().getId(), re.getEjercicio().getNombre(),
                re.getEjercicio().getGrupoMuscular(), re.getDia(), re.getSeries(), re.getRepeticiones());
    }

    public static RutinaDto rutina(Rutina r) {
        if (r == null) return new RutinaDto(null, "Sin rutina asignada", List.of());
        return new RutinaDto(r.getId(), r.getNombre(), r.getItems().stream().map(Mapper::item).toList());
    }

    public static PagoDto pago(Pago p) {
        return new PagoDto(p.getId(), p.getFecha(), p.getMonto(), p.getMetodo());
    }

    public static AsistenciaDto asistencia(Asistencia a) {
        return new AsistenciaDto(a.getFecha(), a.getHora());
    }

    public static EntrenamientoDto entrenamiento(Entrenamiento e) {
        double volumen = e.getSeries().stream().mapToDouble(s -> s.getPeso() * s.getRepeticiones()).sum();
        return new EntrenamientoDto(e.getId(), e.getRutina() != null ? e.getRutina().getNombre() : "Libre",
                e.getFecha(), e.getDuracionMin(), e.getSeries().size(), volumen);
    }
}
