package com.coliseo.gym.security;

import com.coliseo.gym.model.Usuario;
import com.coliseo.gym.repository.UsuarioRepository;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ResponseStatusException;

/** Obtiene el usuario autenticado a partir del token JWT. */
@Component
public class CurrentUser {

    private final UsuarioRepository usuarios;

    public CurrentUser(UsuarioRepository usuarios) {
        this.usuarios = usuarios;
    }

    public Usuario get() {
        var auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "No autenticado");
        }
        return usuarios.findByEmail(auth.getName())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Usuario no encontrado"));
    }
}
