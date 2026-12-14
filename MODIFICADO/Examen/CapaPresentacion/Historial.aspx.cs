
using Examen.CapaLogica;
using System;
using System.Data;
using System.Web.UI;

namespace Examen.CapaPresentacion
{
    public partial class Historial : System.Web.UI.Page
    {
        private Examen_Logica logica = new Examen_Logica();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["IdUsuario"] == null ||
                Session["Rol"] == null)
            {
                Response.Redirect("Login.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!IsPostBack)
            {
                CargarHistorial();
            }
        }

        private void CargarHistorial()
        {
            try
            {
                int idUsuario = Convert.ToInt32(Session["IdUsuario"]);
                string rol = Session["Rol"].ToString();

                DataTable historial;

                if (rol == "Administrador")
                {
                    historial = logica.HistorialAdministrador(idUsuario);
                }
                else
                {
                    historial = logica.HistorialEstudiante(idUsuario);
                }

                gvHistorial.Columns[1].Visible = (rol == "Administrador");

                gvHistorial.DataSource = historial;
                gvHistorial.DataBind();

                if (historial.Rows.Count == 0)
                {
                    lblMensaje.Text = "No hay exámenes registrados todavía.";
                }
                else
                {
                    lblMensaje.Text = "";
                }
            }
            catch (Exception)
            {
                lblMensaje.Text =
                    "No fue posible cargar el historial de exámenes.";
            }
        }

        protected void btnVolver_Click(object sender, EventArgs e)
        {
            Response.Redirect("Inicio.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
