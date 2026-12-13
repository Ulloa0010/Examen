using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;


namespace Examen.CapaDatos
{
    public class Respuesta
    {
        public int IdRespuesta { get; set; }

        public int IdPregunta { get; set; }

        public string Descripcion { get; set; }

        public bool Correcta { get; set; }

        public bool Activa { get; set; }
    }
}
