
using Examen.CapaDatos;
using System;
using System.Collections.Generic;
using System.Data;

namespace Examen.CapaLogica
{
    public class Examen_Logica
    {
        private ExamenDatos datos = new ExamenDatos();

        public int IniciarExamen(int idUsuario)
        {
            return datos.IniciarExamen(idUsuario);
        }

        public List<Pregunta> ObtenerPreguntasPendientes(int idUsuario)
        {
            return datos.ObtenerPreguntasPendientes(idUsuario);
        }

        public void GuardarRespuesta(
            int idUsuario,
            int idExamen,
            int idPregunta,
            int? idRespuesta)
        {
            datos.GuardarRespuesta(
                idUsuario,
                idExamen,
                idPregunta,
                idRespuesta
            );
        }

        public DataTable FinalizarExamen(int idUsuario, int idExamen)
        {
            return datos.FinalizarExamen(idUsuario, idExamen);
        }
        public DataTable HistorialEstudiante(int idUsuario)
        {
            return datos.HistorialEstudiante(idUsuario);
        }

        public DataTable HistorialAdministrador(int idUsuarioAdministrador)
        {
            return datos.HistorialAdministrador(idUsuarioAdministrador);
        }

        public DataTable ObtenerRespuestasIncorrectas(int idUsuario, int idExamen)
        {
            return datos.ObtenerRespuestasIncorrectas(idUsuario, idExamen);
        }

        public DataTable ObtenerRevisionRespuestas(int idUsuario, int idExamen)
        {
            return datos.ObtenerRevisionRespuestas(idUsuario, idExamen);
        }

    }
}
