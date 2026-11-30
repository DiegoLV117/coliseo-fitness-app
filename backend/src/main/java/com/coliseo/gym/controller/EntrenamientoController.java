package com.coliseo.gym.controller;

import com.coliseo.gym.dto.Dtos.EntrenamientoDto;
import com.coliseo.gym.dto.Dtos.EntrenamientoRequest;
import com.coliseo.gym.dto.Dtos.SerieRequest;
import com.coliseo.gym.dto.Mapper;
import com.coliseo.gym.model.Ejercicio;
import com.coliseo.gym.model.Entrenamiento;
import com.coliseo.gym.model.Usuario;
import com.coliseo.gym.repository.EjercicioRepository;
import com.coliseo.gym.repository.EntrenamientoRepository;
import com.coliseo.gym.repository.RutinaRepository;
import com.coliseo.gym.security.CurrentUser;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;
import java.util.List;

@RestController
@RequestMapping("/api/entrenamientos")
@Transactional
public class EntrenamientoController {

    private final EntrenamientoRepository entrenamientos;
    private final RutinaRepository rutinas;
    private final EjercicioRepository ejercicios;
    private final CurrentUser currentUser;

    public EntrenamientoController(EntrenamientoRepository entrenamientos, RutinaRepository rutinas,
                                   EjercicioRepository ejercicios, CurrentUser currentUser) {
        this.entrenamientos = entrenamientos;
        this.rutinas = rutinas;
        this.ejercicios = ejercicios;
        this.currentUser = currentUser;
    }

    /** Historial de entrenamientos del cliente (más recientes primero). */
    @GetMapping
    public List<EntrenamientoDto> listar() {
        return entrenamientos.findByUsuarioIdOrderByFechaDesc(currentUser.get().getId())
                .stream().map(Mapper::entrenamiento).toList();
    }

    /** Registra una sesión completa con sus series. Los pesos se envían en kg. */
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public EntrenamientoDto registrar(@Valid @RequestBody EntrenamientoRequest req) {
        Usuario u = currentUser.get();
        Entrenamiento e = new Entrenamiento();
        e.setUsuario(u);
        e.setFecha(LocalDateTime.now());
        e.setDuracionMin(req.duracionMin());
        if (req.rutinaId() != null) {
            // Solo se asocia si la rutina es del propio cliente
            e.setRutina(rutinas.findById(req.rutinaId())
                    .filter(r -> r.getUsuario().getId().equals(u.getId())).orElse(null));
        }
        for (SerieRequest s : req.series()) {
            Ejercicio ej = ejercicios.findById(s.ejercicioId()).orElseThrow(
                    () -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Ejercicio no encontrado: " + s.ejercicioId()));
            e.agregarSerie(ej, s.numeroSerie(), s.repeticiones(), s.peso());
        }
        return Mapper.entrenamiento(entrenamientos.save(e));
    }
}
