using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace Examen.CapaDatos
{
    public class PersonasDatos
    {
        public List<Persona> Listar()
        {
            List<Persona> lista = new List<Persona>();

            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Persona_Listar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                conexion.Open();

                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    while (lector.Read())
                    {
                        lista.Add(new Persona
                        {
                            IdPersona = Convert.ToInt32(lector["IdPersona"]),
                            Cedula = lector["Cedula"].ToString(),
                            Nombre = lector["Nombre"].ToString(),
                            Telefono = lector["Telefono"] == DBNull.Value
                                ? null
                                : lector["Telefono"].ToString(),
                            IdTipo = Convert.ToInt32(lector["IdTipo"]),
                            TipoPersona = lector["TipoPersona"].ToString()
                        });
                    }
                }
            }

            return lista;
        }

        public void Insertar(Persona persona)
        {
            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Persona_Insertar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@Cedula", SqlDbType.VarChar, 20)
                    .Value = persona.Cedula;

                comando.Parameters.Add("@Nombre", SqlDbType.VarChar, 100)
                    .Value = persona.Nombre;

                comando.Parameters.Add("@Telefono", SqlDbType.VarChar, 20)
                    .Value = (object)persona.Telefono ?? DBNull.Value;

                comando.Parameters.Add("@IdTipo", SqlDbType.Int)
                    .Value = persona.IdTipo;

                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public void Modificar(Persona persona)
        {
            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Persona_Modificar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdPersona", SqlDbType.Int)
                    .Value = persona.IdPersona;

                comando.Parameters.Add("@Cedula", SqlDbType.VarChar, 20)
                    .Value = persona.Cedula;

                comando.Parameters.Add("@Nombre", SqlDbType.VarChar, 100)
                    .Value = persona.Nombre;

                comando.Parameters.Add("@Telefono", SqlDbType.VarChar, 20)
                    .Value = (object)persona.Telefono ?? DBNull.Value;

                comando.Parameters.Add("@IdTipo", SqlDbType.Int)
                    .Value = persona.IdTipo;

                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public void Eliminar(int idPersona)
        {
            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Persona_Eliminar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdPersona", SqlDbType.Int)
                    .Value = idPersona;

                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }
    }
}
