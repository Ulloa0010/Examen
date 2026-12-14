
using System;
using System.Collections.Generic;
using System.Security.Cryptography;
using System.Text.RegularExpressions;
using Examen.CapaDatos;

namespace Examen.CapaLogica
{
    public class UsuariosLogica
    {
        private UsuariosDatos datos = new UsuariosDatos();

        public Usuario IniciarSesion(string correo, string contrasena)
        {
            if (string.IsNullOrWhiteSpace(correo) ||
                string.IsNullOrWhiteSpace(contrasena))
            {
                return null;
            }

            Usuario usuario = datos.ObtenerPorCorreo(correo.Trim());

            if (usuario == null)
                return null;

            if (!usuario.Activo ||
                !VerificarContrasena(contrasena, usuario.ClaveHash))
            {
                return null;
            }

            usuario.ClaveHash = null;

            return usuario;
        }

        public List<Usuario> Listar()
        {
            return datos.Listar();
        }

        public void Insertar(Usuario usuario, string contrasena)
        {
            ValidarUsuario(usuario);

            if (string.IsNullOrWhiteSpace(contrasena))
                throw new Exception("La contraseña es obligatoria.");

            usuario.Correo = usuario.Correo.Trim();
            usuario.ClaveHash = GenerarHash(contrasena);

            datos.Insertar(usuario);
        }

        public void Modificar(Usuario usuario, string nuevaContrasena = null)
        {
            if (usuario == null || usuario.IdUsuario <= 0)
                throw new Exception("El usuario seleccionado no es válido.");

            ValidarUsuario(usuario, false);

            usuario.Correo = usuario.Correo.Trim();

            if (!string.IsNullOrWhiteSpace(nuevaContrasena))
                usuario.ClaveHash = GenerarHash(nuevaContrasena);
            else
                usuario.ClaveHash = null;

            datos.Modificar(usuario);
        }

        public void Eliminar(int idUsuario)
        {
            if (idUsuario <= 0)
                throw new Exception("El usuario seleccionado no es válido.");

            datos.Eliminar(idUsuario);
        }

        private void ValidarUsuario(Usuario usuario, bool validarPersona = true)
        {
            if (usuario == null)
                throw new Exception("Los datos del usuario son obligatorios.");

            if (validarPersona && usuario.IdPersona <= 0)
                throw new Exception("Debe seleccionar una persona.");

            if (usuario.IdRol <= 0)
                throw new Exception("Debe seleccionar un rol.");

            if (string.IsNullOrWhiteSpace(usuario.Correo))
                throw new Exception("El correo es obligatorio.");

            if (usuario.Correo.Trim().Length > 150)
                throw new Exception("El correo no puede superar los 150 caracteres.");

            if (!Regex.IsMatch(
                usuario.Correo.Trim(),
                @"^[^@\s]+@[^@\s]+\.[^@\s]+$"))
            {
                throw new Exception("El correo electrónico no tiene un formato válido.");
            }
        }

        private bool VerificarContrasena(string contrasena, string claveHash)
        {
            try
            {
                string[] partes = claveHash.Split('$');

                if (partes.Length != 4 ||
                    partes[0] != "PBKDF2-SHA256")
                {
                    return false;
                }

                int iteraciones = int.Parse(partes[1]);

                if (iteraciones <= 0)
                    return false;

                byte[] salt = Convert.FromBase64String(partes[2]);
                byte[] hashOriginal = Convert.FromBase64String(partes[3]);

                using (var pbkdf2 = new Rfc2898DeriveBytes(
                    contrasena,
                    salt,
                    iteraciones,
                    HashAlgorithmName.SHA256))
                {
                    byte[] hashCalculado = pbkdf2.GetBytes(hashOriginal.Length);

                    return CompararHashes(hashOriginal, hashCalculado);
                }
            }
            catch
            {
                return false;
            }
        }

        private bool CompararHashes(byte[] original, byte[] calculado)
        {
            if (original.Length != calculado.Length)
                return false;

            int diferencia = 0;

            for (int i = 0; i < original.Length; i++)
            {
                diferencia |= original[i] ^ calculado[i];
            }

            return diferencia == 0;
        }

        public string GenerarHash(string contrasena)
        {
            const int iteraciones = 100000;

            byte[] salt = new byte[16];

            using (var generador = RandomNumberGenerator.Create())
            {
                generador.GetBytes(salt);
            }

            using (var pbkdf2 = new Rfc2898DeriveBytes(
                contrasena,
                salt,
                iteraciones,
                HashAlgorithmName.SHA256))
            {
                byte[] hash = pbkdf2.GetBytes(32);

                return "PBKDF2-SHA256$" +
                       iteraciones + "$" +
                       Convert.ToBase64String(salt) + "$" +
                       Convert.ToBase64String(hash);
            }
        }
    }
}
