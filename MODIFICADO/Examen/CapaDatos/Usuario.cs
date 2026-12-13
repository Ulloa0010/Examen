using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;


namespace Examen.CapaDatos
{
    public class Usuario
    {
        public int IdUsuario { get; set; }
        public int IdPersona { get; set; }
        public int IdRol { get; set; }
        public string Correo { get; set; }
        public string ClaveHash { get; set; }
        public string Nombre { get; set; }
        public string Rol { get; set; }
        public bool Activo { get; set; }
    }
}
