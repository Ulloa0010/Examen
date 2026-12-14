using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace Examen.CapaDatos
{
    public class UsuariosDatos
    {
        public Usuario ObtenerPorCorreo(string correo)
        {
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

                    return new Usuario
                    {
                        IdUsuario = Convert.ToInt32(lector["IdUsuario"]),
                        Correo = lector["Correo"].ToString(),
                        ClaveHash = lector["ClaveHash"].ToString(),
                        IdRol = Convert.ToInt32(lector["IdRol"]),
                        Nombre = lector["Nombre"].ToString(),
                        Rol = lector["Rol"].ToString(),
                        Activo = Convert.ToBoolean(lector["Activo"])
                    };
                }
            }
        }

        public List<Usuario> Listar()
        {
            List<Usuario> lista = new List<Usuario>();

            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Usuario_Listar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                conexion.Open();

                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    while (lector.Read())
                    {
                        lista.Add(new Usuario
                        {
                            IdUsuario = Convert.ToInt32(lector["IdUsuario"]),
                            IdPersona = Convert.ToInt32(lector["IdPersona"]),
                            IdRol = Convert.ToInt32(lector["IdRol"]),
                            Correo = lector["Correo"].ToString(),
                            Nombre = lector["Nombre"].ToString(),
                            Rol = lector["Rol"].ToString(),
                            Activo = Convert.ToBoolean(lector["Activo"])
                        });
                    }
                }
            }

            return lista;
        }

        public void Insertar(Usuario usuario)
        {
            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Usuario_Insertar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdPersona", SqlDbType.Int)
                    .Value = usuario.IdPersona;

                comando.Parameters.Add("@IdRol", SqlDbType.Int)
                    .Value = usuario.IdRol;

                comando.Parameters.Add("@Correo", SqlDbType.VarChar, 150)
                    .Value = usuario.Correo;

                comando.Parameters.Add("@ClaveHash", SqlDbType.VarChar, 255)
                    .Value = usuario.ClaveHash;

                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public void Modificar(Usuario usuario)
        {
            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Usuario_Modificar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdUsuario", SqlDbType.Int)
                    .Value = usuario.IdUsuario;

                comando.Parameters.Add("@IdRol", SqlDbType.Int)
                    .Value = usuario.IdRol;

                comando.Parameters.Add("@Correo", SqlDbType.VarChar, 150)
                    .Value = usuario.Correo;

                comando.Parameters.Add("@ClaveHash", SqlDbType.VarChar, 255)
                    .Value = string.IsNullOrWhiteSpace(usuario.ClaveHash)
                        ? (object)DBNull.Value
                        : usuario.ClaveHash;

                comando.Parameters.Add("@Activo", SqlDbType.Bit)
                    .Value = usuario.Activo;

                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public void Eliminar(int idUsuario)
        {
            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Usuario_Eliminar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdUsuario", SqlDbType.Int)
                    .Value = idUsuario;

                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }
    }
}
