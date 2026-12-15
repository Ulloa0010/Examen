
using Examen.CapaDatos;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace Examen.CapaDatos
{
    public class ExamenDatos
    {
        public int IniciarExamen(int idUsuario)
        {
            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Examen_Iniciar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdUsuario", SqlDbType.Int)
                    .Value = idUsuario;

                conexion.Open();

                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    if (lector.Read())
                        return Convert.ToInt32(lector["IdExamen"]);
                }
            }

            throw new Exception(
                "No fue posible iniciar o recuperar el examen.");
        }

        public List<Pregunta> ObtenerPreguntasPendientes(int idUsuario)
        {
            List<Pregunta> preguntas = new List<Pregunta>();

            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Examen_ObtenerPendiente", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdUsuario", SqlDbType.Int)
                    .Value = idUsuario;

                conexion.Open();

                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    if (!lector.Read())
                        return preguntas;

                    if (!lector.NextResult())
                        return preguntas;

                    while (lector.Read())
                    {
                        int idPregunta =
                            Convert.ToInt32(lector["IdPregunta"]);

                        Pregunta pregunta = preguntas.Find(
                            p => p.IdPregunta == idPregunta);

                        if (pregunta == null)
                        {
                            pregunta = new Pregunta
                            {
                                IdPregunta = idPregunta,
                                IdDetalle = Convert.ToInt32(
                                    lector["IdDetalle"]),
                                Descripcion =
                                    lector["Pregunta"].ToString(),
                                RespuestaSeleccionada =
                                    lector["RespuestaSeleccionada"] == DBNull.Value
                                    ? (int?)null
                                    : Convert.ToInt32(
                                        lector["RespuestaSeleccionada"])
                            };

                            preguntas.Add(pregunta);
                        }

                        if (lector["IdRespuesta"] != DBNull.Value)
                        {
                            pregunta.Respuestas.Add(new Respuesta
                            {
                                IdRespuesta = Convert.ToInt32(
                                    lector["IdRespuesta"]),
                                IdPregunta = idPregunta,
                                Descripcion =
                                    lector["Opcion"].ToString(),
                                Activa = true
                            });
                        }
                    }
                }
            }

            return preguntas;
        }

        public void GuardarRespuesta(
            int idUsuario,
            int idExamen,
            int idPregunta,
            int? idRespuesta)
        {
            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Examen_GuardarRespuesta", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdUsuario", SqlDbType.Int)
                    .Value = idUsuario;

                comando.Parameters.Add("@IdExamen", SqlDbType.Int)
                    .Value = idExamen;

                comando.Parameters.Add("@IdPregunta", SqlDbType.Int)
                    .Value = idPregunta;

                comando.Parameters.Add("@IdRespuesta", SqlDbType.Int)
                    .Value = (object)idRespuesta ?? DBNull.Value;

                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public DataTable FinalizarExamen(int idUsuario, int idExamen)
        {
            DataTable resultado = new DataTable();

            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Examen_Finalizar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdUsuario", SqlDbType.Int)
                    .Value = idUsuario;

                comando.Parameters.Add("@IdExamen", SqlDbType.Int)
                    .Value = idExamen;

                conexion.Open();

                using (SqlDataAdapter adaptador =
                    new SqlDataAdapter(comando))
                {
                    adaptador.Fill(resultado);
                }
            }

            return resultado;
        }

        public DataTable HistorialEstudiante(int idUsuario)
        {
            DataTable historial = new DataTable();

            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Examen_HistorialEstudiante", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdUsuario", SqlDbType.Int)
                    .Value = idUsuario;

                using (SqlDataAdapter adaptador =
                    new SqlDataAdapter(comando))
                {
                    adaptador.Fill(historial);
                }
            }

            return historial;
        }

        public DataTable HistorialAdministrador(int idUsuarioAdministrador)
        {
            DataTable historial = new DataTable();

            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Examen_HistorialAdministrador", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdUsuarioAdministrador", SqlDbType.Int)
                    .Value = idUsuarioAdministrador;

                using (SqlDataAdapter adaptador =
                    new SqlDataAdapter(comando))
                {
                    adaptador.Fill(historial);
                }
            }

            return historial;
        }

        public DataTable ObtenerRespuestasIncorrectas(int idUsuario, int idExamen)
        {
            DataTable respuestas = new DataTable();

            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Examen_RespuestasIncorrectas", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdUsuario", SqlDbType.Int)
                    .Value = idUsuario;

                comando.Parameters.Add("@IdExamen", SqlDbType.Int)
                    .Value = idExamen;

                conexion.Open();

                using (SqlDataAdapter adaptador = new SqlDataAdapter(comando))
                {
                    adaptador.Fill(respuestas);
                }
            }

            return respuestas;
        }

        public DataTable ObtenerRevisionRespuestas(int idUsuario, int idExamen)
        {
            DataTable revision = new DataTable();

            using (SqlConnection conexion = DBconn.ObtenerConexion())
            using (SqlCommand comando = new SqlCommand(
                "usp_Examen_RevisionRespuestas", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                comando.Parameters.Add("@IdUsuario", SqlDbType.Int)
                    .Value = idUsuario;

                comando.Parameters.Add("@IdExamen", SqlDbType.Int)
                    .Value = idExamen;

                conexion.Open();

                using (SqlDataAdapter adaptador = new SqlDataAdapter(comando))
                {
                    adaptador.Fill(revision);
                }
            }

            return revision;
        }

    }
}
