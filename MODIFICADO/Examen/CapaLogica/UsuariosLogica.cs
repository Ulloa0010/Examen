
using System;
using System.Data;
using System.Data.SqlClient;
using System.Security.Cryptography;
using Examen.CapaDatos;

namespace Examen.CapaLogica
{
    public class UsuariosLogica
    {
        public Usuario IniciarSesion(string correo, string contrasena)
        {
            if (string.IsNullOrWhiteSpace(correo) ||
                string.IsNullOrWhiteSpace(contrasena))
            {
                return null;
            }

            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Usuario_ObtenerPorCorreo", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@Correo", SqlDbType.VarChar, 150)
                    .Value = correo.Trim();

                conexion.Open();

                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    if (!lector.Read())
                        return null;

                    string claveHash = lector["ClaveHash"].ToString();

                    bool activo = Convert.ToBoolean(lector["Activo"]);

                    if (!activo || !VerificarContrasena(contrasena, claveHash))
                        return null;

                    return new Usuario
                    {
                        IdUsuario = Convert.ToInt32(lector["IdUsuario"]),
                        Correo = lector["Correo"].ToString(),
                        IdRol = Convert.ToInt32(lector["IdRol"]),
                        Nombre = lector["Nombre"].ToString(),
                        Rol = lector["Rol"].ToString(),
                        Activo = activo
                    };
                }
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
