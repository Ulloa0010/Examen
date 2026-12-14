using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace Examen.CapaDatos
{
    public class Persona
    {
        public int IdPersona { get; set; }
        public string Cedula { get; set; }
        public string Nombre { get; set; }
        public string Telefono { get; set; }
        public int IdTipo { get; set; }
        public string TipoPersona { get; set; }
    }
}
