package com.coliseo.gym.service;

import com.coliseo.gym.dto.Dtos.MembresiaDto;
import com.coliseo.gym.model.Usuario;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

/**
 * Reglas de la membresía MENSUAL de Coliseo.
 * Los días restantes se calculan siempre a partir de la fecha de vencimiento, así que no hay que
 * actualizar nada cada día.
 */
public final class Membresias {

    public static final int DURACION_DIAS = 30;
    public static final double PRECIO_MENSUAL = 600.0;
    /** Con 5 días o menos para vencer se considera "por vencer". */
    public static final int UMBRAL_POR_VENCER = 5;

    public static final String ACTIVA = "ACTIVA";
    public static final String POR_VENCER = "POR_VENCER";
    public static final String VENCIDA = "VENCIDA";
    public static final String SIN_PLAN = "SIN_PLAN";

    private Membresias() {}

    public static long diasRestantes(Usuario u) {
        if (u.getMembresiaFin() == null) return 0;
        return Math.max(0, ChronoUnit.DAYS.between(LocalDate.now(), u.getMembresiaFin()));
    }

    public static String estado(Usuario u) {
        if (u.getMembresiaFin() == null) return SIN_PLAN;
        if (u.getMembresiaFin().isBefore(LocalDate.now())) return VENCIDA;
        return diasRestantes(u) <= UMBRAL_POR_VENCER ? POR_VENCER : ACTIVA;
    }

    public static MembresiaDto dto(Usuario u) {
        return new MembresiaDto("Mensual", PRECIO_MENSUAL, u.getMembresiaInicio(), u.getMembresiaFin(),
                diasRestantes(u), DURACION_DIAS, estado(u));
    }

    /**
     * Renueva 30 días. Si la membresía sigue vigente, los días nuevos se suman al final
     * (no se pierden los que le quedaban); si ya venció, se cuentan desde hoy.
     * Devuelve el primer día del periodo pagado.
     */
    public static LocalDate renovar(Usuario u) {
        LocalDate hoy = LocalDate.now();
        boolean vigente = u.getMembresiaFin() != null && !u.getMembresiaFin().isBefore(hoy);
        LocalDate base = vigente ? u.getMembresiaFin() : hoy;
        if (!vigente) u.setMembresiaInicio(hoy);
        u.setMembresiaFin(base.plusDays(DURACION_DIAS));
        return base;
    }
}
