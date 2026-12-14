
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.Script.Serialization;

namespace Examen.CapaDatos
{
    public class PreguntasDatos
    {
        public List<Pregunta> Listar()
        {
            List<Pregunta> lista = new List<Pregunta>();

            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Pregunta_Listar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                conexion.Open();

                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    while (lector.Read())
                    {
                        lista.Add(new Pregunta
                        {
                            IdPregunta = Convert.ToInt32(lector["IdPregunta"]),
                            Descripcion = lector["Descripcion"].ToString(),
                            Activa = Convert.ToBoolean(lector["Activa"])
                        });
                    }
                }
            }

            return lista;
        }

        public Pregunta ObtenerConRespuestas(int idPregunta)
        {
            Pregunta pregunta = null;

            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Pregunta_ObtenerConRespuestas", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdPregunta", SqlDbType.Int)
                    .Value = idPregunta;

                conexion.Open();

                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    if (lector.Read())
                    {
                        pregunta = new Pregunta
                        {
                            IdPregunta = Convert.ToInt32(lector["IdPregunta"]),
                            Descripcion = lector["Descripcion"].ToString(),
                            Activa = Convert.ToBoolean(lector["Activa"])
                        };
                    }

                    if (pregunta != null && lector.NextResult())
                    {
                        while (lector.Read())
                        {
                            pregunta.Respuestas.Add(new Respuesta
                            {
                                IdRespuesta = Convert.ToInt32(lector["IdRespuesta"]),
                                IdPregunta = idPregunta,
                                Descripcion = lector["Descripcion"].ToString(),
                                Correcta = Convert.ToBoolean(lector["Correcta"]),
                                Activa = Convert.ToBoolean(lector["Activa"])
                            });
                        }
                    }
                }
            }

            return pregunta;
        }

        public int Guardar(Pregunta pregunta)
        {
            JavaScriptSerializer serializador = new JavaScriptSerializer();

            string respuestasJson = serializador.Serialize(pregunta.Respuestas);

            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Pregunta_Guardar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdPregunta", SqlDbType.Int)
                    .Value = pregunta.IdPregunta == 0
                        ? (object)DBNull.Value
                        : pregunta.IdPregunta;

                comando.Parameters.Add("@Descripcion", SqlDbType.VarChar, 500)
                    .Value = pregunta.Descripcion;

                comando.Parameters.Add("@Activa", SqlDbType.Bit)
                    .Value = pregunta.Activa;

                comando.Parameters.Add("@Respuestas", SqlDbType.NVarChar, -1)
                    .Value = respuestasJson;

                conexion.Open();

                return Convert.ToInt32(comando.ExecuteScalar());
            }
        }

        public void Eliminar(int idPregunta)
        {
            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Pregunta_Eliminar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdPregunta", SqlDbType.Int)
                    .Value = idPregunta;

                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public void Desactivar(int idPregunta)
        {
            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Pregunta_Desactivar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdPregunta", SqlDbType.Int)
                    .Value = idPregunta;

                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }
    }
}
