package com.coliseo.gym.service;

import com.coliseo.gym.dto.Dtos.AsistenciaResumenDto;
import com.coliseo.gym.model.Asistencia;
import com.coliseo.gym.repository.AsistenciaRepository;
import org.springframework.stereotype.Service;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

@Service
public class AsistenciaService {

    private final AsistenciaRepository asistencias;

    public AsistenciaService(AsistenciaRepository asistencias) {
        this.asistencias = asistencias;
    }

    /** Visitas del mes, racha de días seguidos y días de esta semana en los que asistió. */
    public AsistenciaResumenDto resumen(Long usuarioId) {
        LocalDate hoy = LocalDate.now();
        LocalDate inicioMes = hoy.withDayOfMonth(1);
        LocalDate lunes = hoy.with(DayOfWeek.MONDAY);

        // Se leen 60 días atrás: alcanza para el mes en curso y para calcular la racha.
        List<Asistencia> recientes = asistencias
                .findByUsuarioIdAndFechaGreaterThanEqualOrderByFechaDesc(usuarioId, hoy.minusDays(60));
        Set<LocalDate> fechas = new HashSet<>();
        recientes.forEach(a -> fechas.add(a.getFecha()));

        int visitasMes = (int) fechas.stream().filter(f -> !f.isBefore(inicioMes)).count();
        List<Integer> diasSemana = fechas.stream()
                .filter(f -> !f.isBefore(lunes) && !f.isAfter(hoy))
                .map(f -> f.getDayOfWeek().getValue()).sorted().toList();

        boolean asistioHoy = fechas.contains(hoy);
        LocalDate dia = asistioHoy ? hoy : hoy.minusDays(1); // la racha no se rompe hasta que pasa el día
        int racha = 0;
        while (fechas.contains(dia)) {
            racha++;
            dia = dia.minusDays(1);
        }
        return new AsistenciaResumenDto(visitasMes, racha, diasSemana, asistioHoy);
    }
}
