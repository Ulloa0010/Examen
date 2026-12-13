using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace Examen.CapaDatos
{
    public class Pregunta
    {
        public int IdPregunta { get; set; }

        public string Descripcion { get; set; }

        public bool Activa { get; set; }

        public int IdDetalle { get; set; }

        public int? RespuestaSeleccionada { get; set; }

        public List<Respuesta> Respuestas { get; set; }

        public Pregunta()
        {
            Respuestas = new List<Respuesta>();
        }
    }
}
