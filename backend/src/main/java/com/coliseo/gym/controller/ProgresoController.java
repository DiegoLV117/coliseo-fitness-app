package com.coliseo.gym.controller;

import com.coliseo.gym.dto.Dtos.*;
import com.coliseo.gym.model.Entrenamiento;
import com.coliseo.gym.model.MedidaCorporal;
import com.coliseo.gym.model.SerieRegistrada;
import com.coliseo.gym.model.Usuario;
import com.coliseo.gym.repository.*;
import com.coliseo.gym.security.CurrentUser;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

@RestController
@RequestMapping("/api")
@Transactional
public class ProgresoController {

    private final EntrenamientoRepository entrenamientos;
    private final MedidaCorporalRepository medidas;
    private final SerieRegistradaRepository series;
    private final AsistenciaRepository asistencias;
    private final UsuarioRepository usuarios;
    private final CurrentUser currentUser;

    public ProgresoController(EntrenamientoRepository entrenamientos, MedidaCorporalRepository medidas,
                              SerieRegistradaRepository series, AsistenciaRepository asistencias,
                              UsuarioRepository usuarios, CurrentUser currentUser) {
        this.entrenamientos = entrenamientos;
        this.medidas = medidas;
        this.series = series;
        this.asistencias = asistencias;
        this.usuarios = usuarios;
        this.currentUser = currentUser;
    }

    /** GET /api/progreso?rango=semana|mes|anio */
    @GetMapping("/progreso")
    public ProgresoDto progreso(@RequestParam(defaultValue = "mes") String rango) {
        Usuario u = currentUser.get();
        LocalDate hoy = LocalDate.now();
        boolean anio = rango.equalsIgnoreCase("anio") || rango.equalsIgnoreCase("año") || rango.equalsIgnoreCase("ano");
        LocalDate desde = rango.equalsIgnoreCase("semana") ? hoy.minusDays(6)
                : anio ? hoy.minusDays(364) : hoy.minusDays(29);

        List<PuntoDto> peso = medidas.findByUsuarioIdAndFechaGreaterThanEqualOrderByFechaAsc(u.getId(), desde)
                .stream().map(m -> new PuntoDto(m.getFecha().toString(), m.getPeso())).toList();

        List<PuntoDto> cargas = entrenamientos
                .findByUsuarioIdAndFechaGreaterThanEqualOrderByFechaAsc(u.getId(), desde.atStartOfDay())
                .stream()
                .map(e -> new PuntoDto(e.getFecha().toLocalDate().toString(), pesoMaximo(e)))
                .toList();

        // Asistencia por semana (4 semanas, o 12 si el rango es "año")
        int semanas = anio ? 12 : 4;
        LocalDate lunesActual = hoy.with(DayOfWeek.MONDAY);
        LocalDate primerLunes = lunesActual.minusWeeks(semanas - 1L);
        var visitas = asistencias.findByUsuarioIdAndFechaGreaterThanEqualOrderByFechaDesc(u.getId(), primerLunes);
        List<PuntoDto> porSemana = new ArrayList<>();
        for (int i = 0; i < semanas; i++) {
            LocalDate ini = primerLunes.plusWeeks(i);
            LocalDate fin = ini.plusDays(6);
            long n = visitas.stream().filter(a -> !a.getFecha().isBefore(ini) && !a.getFecha().isAfter(fin)).count();
            porSemana.add(new PuntoDto(ini.toString(), n));
        }
        int visitasMes = (int) asistencias
                .findByUsuarioIdAndFechaGreaterThanEqualOrderByFechaDesc(u.getId(), hoy.withDayOfMonth(1)).size();

        // Double.valueOf evita un NullPointerException al desempaquetar si el cliente aún no tiene peso.
        Double pesoActual = peso.isEmpty() ? u.getPeso() : Double.valueOf(peso.get(peso.size() - 1).valor());
        Double variacion = peso.size() >= 2
                ? Math.round((peso.get(peso.size() - 1).valor() - peso.get(0).valor()) * 10.0) / 10.0
                : null;

        return new ProgresoDto(peso, cargas, porSemana, visitasMes,
                series.pesoMaximo(u.getId(), "Press de banca"), pesoActual, variacion);
    }

    /** POST /api/medidas  → registra el peso corporal de hoy. */
    @PostMapping("/medidas")
    @ResponseStatus(HttpStatus.CREATED)
    public PuntoDto registrarMedida(@Valid @RequestBody MedidaRequest req) {
        Usuario u = currentUser.get();
        LocalDate hoy = LocalDate.now();
        MedidaCorporal m = medidas.findByUsuarioIdAndFecha(u.getId(), hoy).orElseGet(MedidaCorporal::new);
        m.setUsuario(u);
        m.setFecha(hoy);
        m.setPeso(req.peso());
        m.setPorcentajeGrasa(req.porcentajeGrasa());
        medidas.save(m);
        u.setPeso(req.peso());
        usuarios.save(u);
        return new PuntoDto(hoy.toString(), req.peso());
    }

    private double pesoMaximo(Entrenamiento e) {
        return e.getSeries().stream().map(SerieRegistrada::getPeso)
                .max(Comparator.naturalOrder()).orElse(0.0);
    }
}
