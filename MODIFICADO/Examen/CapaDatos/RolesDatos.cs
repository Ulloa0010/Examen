
using Examen.CapaDatos;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace Examen.CapaDatos
{
    public class RolesDatos
    {
        public List<Rol> Listar()
        {
            List<Rol> lista = new List<Rol>();

            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Roles_Listar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                conexion.Open();

                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    while (lector.Read())
                    {
                        lista.Add(new Rol
                        {
                            IdRol = Convert.ToInt32(lector["IdRol"]),
                            Descripcion = lector["Descripcion"].ToString()
                        });
                    }
                }
            }

            return lista;
        }

        public void Insertar(string descripcion)
        {
            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Roles_Insertar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@Descripcion", SqlDbType.VarChar, 50)
                    .Value = descripcion;

                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public void Modificar(int idRol, string descripcion)
        {
            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Roles_Modificar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdRol", SqlDbType.Int)
                    .Value = idRol;

                comando.Parameters.Add("@Descripcion", SqlDbType.VarChar, 50)
                    .Value = descripcion;

                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public void Eliminar(int idRol)
        {
            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Roles_Eliminar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdRol", SqlDbType.Int)
                    .Value = idRol;

                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }
    }
}
