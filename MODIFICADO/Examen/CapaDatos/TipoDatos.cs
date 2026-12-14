
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace Examen.CapaDatos
{
    public class TiposDatos
    {
        public List<Tipo> Listar()
        {
            List<Tipo> lista = new List<Tipo>();

            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Tipo_Listar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                conexion.Open();

                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    while (lector.Read())
                    {
                        lista.Add(new Tipo
                        {
                            IdTipo = Convert.ToInt32(lector["IdTipo"]),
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
                "usp_Tipo_Insertar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@Descripcion", SqlDbType.VarChar, 50)
                    .Value = descripcion;

                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public void Modificar(int idTipo, string descripcion)
        {
            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Tipo_Modificar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdTipo", SqlDbType.Int)
                    .Value = idTipo;

                comando.Parameters.Add("@Descripcion", SqlDbType.VarChar, 50)
                    .Value = descripcion;

                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public void Eliminar(int idTipo)
        {
            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Tipo_Eliminar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdTipo", SqlDbType.Int)
                    .Value = idTipo;

                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }
    }
}
