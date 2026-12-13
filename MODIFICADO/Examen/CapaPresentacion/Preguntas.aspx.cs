
using System;
using System.Collections.Generic;
using System.Web.UI;
using System.Web.UI.WebControls;
using Examen.CapaDatos;
using Examen.CapaLogica;

namespace Examen.CapaPresentacion
{
    public partial class Preguntas : System.Web.UI.Page
    {
        private Examen_Logica logica = new Examen_Logica();

        private List<Pregunta> PreguntasActuales
        {
            get
            {
                return Session["PreguntasExamen"] as List<Pregunta>;
            }
            set
            {
                Session["PreguntasExamen"] = value;
            }
        }

        private int IdExamen
        {
            get
            {
                return Session["IdExamen"] == null
                    ? 0
                    : Convert.ToInt32(Session["IdExamen"]);
            }
            set
            {
                Session["IdExamen"] = value;
            }
        }

        private int IndiceActual
        {
            get
            {
                return ViewState["IndiceActual"] == null
                    ? 0
                    : Convert.ToInt32(ViewState["IndiceActual"]);
            }
            set
            {
                ViewState["IndiceActual"] = value;
            }
        }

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
                try
                {
                    int idUsuario = Convert.ToInt32(Session["IdUsuario"]);

                    IdExamen = logica.IniciarExamen(idUsuario);

                    PreguntasActuales =
                        logica.ObtenerPreguntasPendientes(idUsuario);

                    IndiceActual = 0;

                    if (PreguntasActuales == null ||
                        PreguntasActuales.Count == 0)
                    {
                        lblMensaje.Text = "No hay preguntas disponibles.";
                        btnAnterior.Enabled = false;
                        btnSiguiente.Enabled = false;
                        btnFinalizar.Enabled = false;
                    }
                    else
                    {
                        MostrarPregunta();
                    }
                }
                catch
                {
                    lblMensaje.Text =
                        "Ocurrió un error al cargar el examen. Inténtalo nuevamente.";

                    btnAnterior.Enabled = false;
                    btnSiguiente.Enabled = false;
                    btnFinalizar.Enabled = false;
                }
            }
        }

        private void MostrarPregunta()
        {
            List<Pregunta> preguntas = PreguntasActuales;

            if (preguntas == null || preguntas.Count == 0)
                return;

            Pregunta pregunta = preguntas[IndiceActual];

            lblProgreso.Text =
                "Pregunta " + (IndiceActual + 1) +
                " de " + preguntas.Count;

            lblPregunta.Text = Server.HtmlEncode(pregunta.Descripcion);

            rblRespuestas.Items.Clear();

            foreach (Respuesta respuesta in pregunta.Respuestas)
            {
                ListItem opcion = new ListItem(
                    Server.HtmlEncode(respuesta.Descripcion),
                    respuesta.IdRespuesta.ToString()
                );

                rblRespuestas.Items.Add(opcion);
            }

            if (pregunta.RespuestaSeleccionada.HasValue)
            {
                ListItem seleccionada = rblRespuestas.Items.FindByValue(
                    pregunta.RespuestaSeleccionada.Value.ToString()
                );

                if (seleccionada != null)
                    seleccionada.Selected = true;
            }

            btnAnterior.Enabled = IndiceActual > 0;

            btnSiguiente.Visible =
                IndiceActual < preguntas.Count - 1;

            btnFinalizar.Visible = true;
        }


        private void GuardarRespuestaActual()
        {
            List<Pregunta> preguntas = PreguntasActuales;

            if (preguntas == null || preguntas.Count == 0)
                return;

            Pregunta pregunta = preguntas[IndiceActual];

            int? idRespuesta = null;

            if (!string.IsNullOrEmpty(rblRespuestas.SelectedValue))
            {
                idRespuesta = Convert.ToInt32(
                    rblRespuestas.SelectedValue
                );
            }

            int idUsuario = Convert.ToInt32(Session["IdUsuario"]);

            logica.GuardarRespuesta(
                idUsuario,
                IdExamen,
                pregunta.IdPregunta,
                idRespuesta
            );

            pregunta.RespuestaSeleccionada = idRespuesta;
        }

        protected void btnSiguiente_Click(object sender, EventArgs e)
        {
            try
            {
                GuardarRespuestaActual();

                List<Pregunta> preguntas = PreguntasActuales;

                if (IndiceActual < preguntas.Count - 1)
                {
                    IndiceActual++;
                    MostrarPregunta();
                }
            }
            catch
            {
                lblMensaje.Text =
                    "No fue posible guardar la respuesta. Inténtalo nuevamente.";
            }
        }

        protected void btnAnterior_Click(object sender, EventArgs e)
        {
            try
            {
                GuardarRespuestaActual();

                if (IndiceActual > 0)
                {
                    IndiceActual--;
                    MostrarPregunta();
                }
            }
            catch
            {
                lblMensaje.Text =
                    "No fue posible guardar la respuesta. Inténtalo nuevamente.";
            }
        }

        protected void btnFinalizar_Click(object sender, EventArgs e)
        {
            try
            {
                GuardarRespuestaActual();

                int idUsuario = Convert.ToInt32(Session["IdUsuario"]);

                System.Data.DataTable resultado =
                    logica.FinalizarExamen(idUsuario, IdExamen);

                if (resultado.Rows.Count > 0)
                {
                    Session["ResultadoExamen"] = resultado;

                    Response.Redirect("Notafinal.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                }
                else
                {
                    lblMensaje.Text =
                        "No se pudo obtener el resultado del examen.";
                }
            }
            catch
            {
                lblMensaje.Text =
                    "Ocurrió un error al finalizar el examen. Inténtalo nuevamente.";
            }
        }

    }
}
