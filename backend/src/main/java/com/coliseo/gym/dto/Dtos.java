package com.coliseo.gym.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;

/** Objetos de entrada/salida de la API, agrupados en un solo archivo. */
public class Dtos {

    // ---------- Auth y usuario ----------
    public record LoginRequest(@NotBlank String email, @NotBlank String password) {}

    public record MembresiaDto(String plan, double precio, LocalDate inicio, LocalDate fin,
                               long diasRestantes, int duracionDias, String estado) {}

    public record UsuarioDto(Long id, String nombre, String email, String telefono, String rol, String entrenador,
                             Integer edad, Double peso, Double altura, boolean notificaciones,
                             MembresiaDto membresia) {}

    public record AuthResponse(String token, UsuarioDto usuario) {}

    public record PerfilRequest(String nombre, String telefono, Integer edad, Double peso, Double altura,
                                Boolean notificaciones) {}

    // ---------- Administración ----------
    public record ClienteRequest(@NotBlank String nombre, @NotBlank @Email String email, String telefono,
                                 String password, String entrenador) {}

    public record PagoRequest(@NotNull @Positive Double monto, @NotBlank String metodo) {}

    public record PagoDto(Long id, LocalDate fecha, double monto, String metodo) {}

    public record ClienteResumenDto(Long id, String nombre, String email, String telefono,
                                    long diasRestantes, String estado, LocalDate fin) {}

    public record AdminResumenDto(long clientesActivos, long porVencer, long vencidas, double ingresosMes) {}

    public record ClienteDetalleDto(UsuarioDto cliente, RutinaDto rutina, List<AsistenciaDto> asistencias,
                                    List<PagoDto> pagos) {}

    // ---------- Rutinas ----------
    public record ItemDto(Long ejercicioId, String nombre, String grupoMuscular, Integer dia,
                          Integer series, Integer repeticiones) {}

    public record RutinaDto(Long id, String nombre, List<ItemDto> items) {}

    public record ItemRequest(@NotNull Long ejercicioId, @NotNull @Min(1) @Max(7) Integer dia,
                              Integer series, Integer repeticiones) {}

    public record RutinaRequest(@NotBlank String nombre, @NotNull List<@Valid ItemRequest> items) {}

    // ---------- Asistencia ----------
    public record AsistenciaDto(LocalDate fecha, LocalTime hora) {}

    public record AsistenciaResumenDto(int visitasMes, int racha, List<Integer> diasSemana, boolean asistioHoy) {}

    // ---------- Pantalla de inicio del cliente ----------
    public record InicioDto(String nombre, MembresiaDto membresia, List<ItemDto> ejerciciosHoy,
                            AsistenciaResumenDto asistencia, List<String> avisos) {}

    // ---------- Entrenamientos ----------
    public record SerieRequest(@NotNull Long ejercicioId, @NotNull Integer numeroSerie,
                               @NotNull Integer repeticiones, @NotNull Double peso) {}

    public record EntrenamientoRequest(Long rutinaId, Integer duracionMin,
                                       @NotEmpty List<@Valid SerieRequest> series) {}

    public record EntrenamientoDto(Long id, String rutina, LocalDateTime fecha, Integer duracionMin,
                                   int totalSeries, double volumenTotal) {}

    // ---------- Progreso ----------
    public record MedidaRequest(@NotNull Double peso, Double porcentajeGrasa) {}

    public record PuntoDto(String fecha, double valor) {}

    public record ProgresoDto(List<PuntoDto> pesoCorporal, List<PuntoDto> cargas, List<PuntoDto> asistenciaSemanal,
                              int visitasMes, Double recordPressBanca, Double pesoActual, Double variacionPeso) {}
}
