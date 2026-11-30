package com.coliseo.gym.controller;

import com.coliseo.gym.model.Ejercicio;
import com.coliseo.gym.repository.EjercicioRepository;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@RestController
@RequestMapping("/api/ejercicios")
public class EjercicioController {

    private final EjercicioRepository ejercicios;

    public EjercicioController(EjercicioRepository ejercicios) {
        this.ejercicios = ejercicios;
    }

    /** GET /api/ejercicios?musculo=Pecho&q=press */
    @GetMapping
    public List<Ejercicio> listar(@RequestParam(required = false) String musculo,
                                  @RequestParam(required = false) String q) {
        return ejercicios.findAllByOrderByNombreAsc().stream()
                .filter(e -> musculo == null || musculo.isBlank() || musculo.equalsIgnoreCase("Todos")
                        || e.getGrupoMuscular().equalsIgnoreCase(musculo))
                .filter(e -> q == null || q.isBlank() || e.getNombre().toLowerCase().contains(q.toLowerCase()))
                .toList();
    }

    @GetMapping("/{id}")
    public Ejercicio detalle(@PathVariable Long id) {
        return ejercicios.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Ejercicio no encontrado"));
    }
}
