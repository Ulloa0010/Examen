using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using Examen.CapaLogica;
using Examen.CapaDatos;

namespace Examen.CapaPresentacion
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && Session["IdUsuario"] != null)
            {
                Response.Redirect("Inicio.aspx");
            }
        }

        protected void btnIniciarSesion_Click(object sender, EventArgs e)
        {
            string correo = txtCorreo.Text.Trim();
            string contrasena = txtContrasena.Text;

            UsuariosLogica logica = new UsuariosLogica();

            try
            {
                Usuario usuario = logica.IniciarSesion(correo, contrasena);

                if (usuario == null)
                {
                    lblMensaje.Text = "Correo o contraseña incorrectos, o usuario inactivo.";
                    return;
                }

                Session["IdUsuario"] = usuario.IdUsuario;
                Session["Nombre"] = usuario.Nombre;
                Session["Correo"] = usuario.Correo;
                Session["IdRol"] = usuario.IdRol;
                Session["Rol"] = usuario.Rol;

                Response.Redirect("Inicio.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception)
            {
                lblMensaje.Text = "Ocurrió un error al iniciar sesión. Inténtelo nuevamente.";
            }
        }
    }
}
