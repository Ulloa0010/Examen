
using System;
using System.Collections.Generic;
using Examen.CapaDatos;

namespace Examen.CapaLogica
{
    public class PreguntasLogica
    {
        private PreguntasDatos datos = new PreguntasDatos();

        public List<Pregunta> Listar()
        {
            return datos.Listar();
        }

        public Pregunta ObtenerConRespuestas(int idPregunta)
        {
            if (idPregunta <= 0)
                throw new Exception("El identificador de la pregunta no es válido.");

            return datos.ObtenerConRespuestas(idPregunta);
        }

        public int Guardar(Pregunta pregunta)
        {
            if (pregunta == null)
                throw new Exception("La pregunta no es válida.");

            if (string.IsNullOrWhiteSpace(pregunta.Descripcion))
                throw new Exception("La descripción de la pregunta es obligatoria.");

            if (pregunta.Descripcion.Trim().Length > 500)
                throw new Exception("La pregunta no puede superar los 500 caracteres.");

            if (pregunta.Respuestas == null || pregunta.Respuestas.Count < 2)
                throw new Exception("La pregunta debe tener al menos dos respuestas.");

            int respuestasActivas = 0;
            int respuestasCorrectas = 0;

            foreach (Respuesta respuesta in pregunta.Respuestas)
            {
                if (respuesta == null)
                    throw new Exception("Hay una respuesta inválida.");

                if (string.IsNullOrWhiteSpace(respuesta.Descripcion))
                    throw new Exception("Todas las respuestas deben tener una descripción.");

                if (respuesta.Descripcion.Trim().Length > 500)
                    throw new Exception("Una respuesta supera los 500 caracteres.");

                respuesta.Descripcion = respuesta.Descripcion.Trim();

                if (respuesta.Activa)
                    respuestasActivas++;

                if (respuesta.Correcta)
                {
                    respuestasCorrectas++;

                    if (!respuesta.Activa)
                        throw new Exception("La respuesta correcta debe estar activa.");
                }
            }

            if (respuestasActivas < 2)
                throw new Exception("Debe haber al menos dos respuestas activas.");

            if (respuestasCorrectas != 1)
                throw new Exception("Debe existir exactamente una respuesta correcta.");

            pregunta.Descripcion = pregunta.Descripcion.Trim();

            return datos.Guardar(pregunta);
        }

        public void Eliminar(int idPregunta)
        {
            if (idPregunta <= 0)
                throw new Exception("El identificador de la pregunta no es válido.");

            datos.Eliminar(idPregunta);
        }

        public void Desactivar(int idPregunta)
        {
            if (idPregunta <= 0)
                throw new Exception("El identificador de la pregunta no es válido.");

            datos.Desactivar(idPregunta);
        }
    }
}
