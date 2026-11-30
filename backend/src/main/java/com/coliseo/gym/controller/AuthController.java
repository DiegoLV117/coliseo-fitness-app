package com.coliseo.gym.controller;

import com.coliseo.gym.dto.Dtos.AuthResponse;
import com.coliseo.gym.dto.Dtos.LoginRequest;
import com.coliseo.gym.dto.Mapper;
import com.coliseo.gym.model.Usuario;
import com.coliseo.gym.repository.UsuarioRepository;
import com.coliseo.gym.security.JwtService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

/** No hay registro público: los clientes los da de alta el administrador del gimnasio. */
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final UsuarioRepository usuarios;
    private final PasswordEncoder encoder;
    private final JwtService jwt;

    public AuthController(UsuarioRepository usuarios, PasswordEncoder encoder, JwtService jwt) {
        this.usuarios = usuarios;
        this.encoder = encoder;
        this.jwt = jwt;
    }

    @PostMapping("/login")
    public AuthResponse login(@Valid @RequestBody LoginRequest req) {
        Usuario u = usuarios.findByEmail(req.email().trim().toLowerCase())
                .filter(x -> encoder.matches(req.password(), x.getPassword()))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Correo o contraseña incorrectos"));
        return new AuthResponse(jwt.generar(u.getEmail(), u.getRol().name()), Mapper.usuario(u));
    }
}
