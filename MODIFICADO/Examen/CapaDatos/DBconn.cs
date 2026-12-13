using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Configuration;

namespace Examen.CapaDatos
{
    public class DBconn
    {
        public static SqlConnection ObtenerConexion()
        {
            string cadena = ConfigurationManager
                .ConnectionStrings["conexion"].ConnectionString;

            return new SqlConnection(cadena);
        }
    }
}
