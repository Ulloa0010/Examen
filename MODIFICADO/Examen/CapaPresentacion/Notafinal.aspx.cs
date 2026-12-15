
using System;
using System.Data;
using System.Web.UI;
using Examen.CapaLogica;

namespace Examen.CapaPresentacion
{
    public partial class Notafinal : System.Web.UI.Page
    {
        private Examen_Logica logica = new Examen_Logica();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["IdUsuario"] == null)
            {
                Response.Redirect("Login.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!IsPostBack)
            {
                if (Session["ResultadoExamen"] == null ||
                    Session["IdExamen"] == null)
                {
                    Response.Redirect("Inicio.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                MostrarResultado();
                MostrarRevision();
            }
        }

        private void MostrarResultado()
        {
            DataTable resultado =
                Session["ResultadoExamen"] as DataTable;

            if (resultado == null || resultado.Rows.Count == 0)
                return;

            DataRow fila = resultado.Rows[0];

            lblNota.Text = Convert.ToDecimal(fila["Nota"])
                .ToString("0.00");

            lblTotal.Text = fila["TotalPreguntas"].ToString();

            lblCorrectas.Text =
                fila["RespuestasCorrectas"].ToString();

            lblIncorrectas.Text =
                fila["RespuestasIncorrectas"].ToString();

            lblResultado.Text = fila["Resultado"].ToString();
        }

        private void MostrarRevision()
        {
            int idUsuario = Convert.ToInt32(Session["IdUsuario"]);
            int idExamen = Convert.ToInt32(Session["IdExamen"]);

            DataTable revision =
                logica.ObtenerRevisionRespuestas(idUsuario, idExamen);

            gvRevision.DataSource = revision;
            gvRevision.DataBind();
        }

        protected void btnInicio_Click(object sender, EventArgs e)
        {
            Session.Remove("ResultadoExamen");
            Session.Remove("PreguntasExamen");
            Session.Remove("IdExamen");

            Response.Redirect("Inicio.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
