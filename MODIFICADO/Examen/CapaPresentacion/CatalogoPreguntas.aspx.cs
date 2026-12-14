
using Examen.CapaDatos;
using Examen.CapaLogica;
using System;
using System.Collections.Generic;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Examen.CapaPresentacion
{
    public partial class CatalogoPreguntas : System.Web.UI.Page
    {
        private PreguntasLogica logica = new PreguntasLogica();

        [Serializable]
        public class RespuestaFormulario
        {
            public int IdRespuesta { get; set; }
            public string Descripcion { get; set; }
            public bool Correcta { get; set; }
            public bool Activa { get; set; }
        }

        private List<RespuestaFormulario> RespuestasFormulario
        {
            get
            {
                if (ViewState["RespuestasFormulario"] == null)
                    ViewState["RespuestasFormulario"] =
                        CrearRespuestasIniciales();

                return (List<RespuestaFormulario>)
                    ViewState["RespuestasFormulario"];
            }
            set
            {
                ViewState["RespuestasFormulario"] = value;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["IdUsuario"] == null ||
                Session["Rol"] == null ||
                Session["Rol"].ToString() != "Administrador")
            {
                Response.Redirect("Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                CargarRespuestas();
                CargarPreguntas();
            }
        }

        private List<RespuestaFormulario> CrearRespuestasIniciales()
        {
            List<RespuestaFormulario> lista =
                new List<RespuestaFormulario>();

            for (int i = 0; i < 4; i++)
            {
                lista.Add(new RespuestaFormulario
                {
                    IdRespuesta = 0,
                    Descripcion = "",
                    Correcta = false,
                    Activa = true
                });
            }

            return lista;
        }

        private void CargarRespuestas()
        {
            rptRespuestas.DataSource = RespuestasFormulario;
            rptRespuestas.DataBind();
        }

        private List<RespuestaFormulario> ObtenerRespuestasFormulario()
        {
            List<RespuestaFormulario> lista =
                new List<RespuestaFormulario>();

            foreach (RepeaterItem item in rptRespuestas.Items)
            {
                HiddenField hfIdRespuesta =
                    (HiddenField)item.FindControl("hfIdRespuesta");

                TextBox txtRespuesta =
                    (TextBox)item.FindControl("txtRespuesta");

                RadioButton rbCorrecta =
                    (RadioButton)item.FindControl("rbCorrecta");

                CheckBox chkRespuestaActiva =
                    (CheckBox)item.FindControl("chkRespuestaActiva");

                lista.Add(new RespuestaFormulario
                {
                    IdRespuesta = string.IsNullOrWhiteSpace(hfIdRespuesta.Value)
                        ? 0
                        : Convert.ToInt32(hfIdRespuesta.Value),

                    Descripcion = txtRespuesta.Text.Trim(),
                    Correcta = rbCorrecta.Checked,
                    Activa = chkRespuestaActiva.Checked
                });
            }

            return lista;
        }

        private void ActualizarRespuestas()
        {
            RespuestasFormulario = ObtenerRespuestasFormulario();
        }

        private void CargarPreguntas()
        {
            gvPreguntas.DataSource = logica.Listar();
            gvPreguntas.DataBind();
        }

        protected void btnAgregarRespuesta_Click(object sender, EventArgs e)
        {
            ActualizarRespuestas();

            RespuestasFormulario.Add(new RespuestaFormulario
            {
                IdRespuesta = 0,
                Descripcion = "",
                Correcta = false,
                Activa = true
            });

            CargarRespuestas();
            lblMensaje.Text = "";
        }

        protected void btnGuardar_Click(object sender, EventArgs e)
        {
            try
            {
                ActualizarRespuestas();

                if (string.IsNullOrWhiteSpace(txtDescripcion.Text))
                {
                    lblMensaje.Text =
                        "La descripción de la pregunta es obligatoria.";
                    return;
                }

                Pregunta pregunta = new Pregunta
                {
                    IdPregunta = string.IsNullOrWhiteSpace(hfIdPregunta.Value)
                        ? 0
                        : Convert.ToInt32(hfIdPregunta.Value),

                    Descripcion = txtDescripcion.Text.Trim(),
                    Activa = Convert.ToBoolean(ddlActiva.SelectedValue),
                    Respuestas = new List<Respuesta>()
                };

                foreach (RespuestaFormulario respuesta in RespuestasFormulario)
                {
                    pregunta.Respuestas.Add(new Respuesta
                    {
                        IdRespuesta = respuesta.IdRespuesta,
                        Descripcion = respuesta.Descripcion,
                        Correcta = respuesta.Correcta,
                        Activa = respuesta.Activa
                    });
                }

                int idPregunta = logica.Guardar(pregunta);

                lblMensaje.Text =
                    "Pregunta y respuestas guardadas correctamente. ID: "
                    + idPregunta;

                LimpiarFormulario();
                CargarPreguntas();
            }
            catch (Exception ex)
            {
                lblMensaje.Text = ex.Message;
            }
        }

        protected void btnLimpiar_Click(object sender, EventArgs e)
        {
            LimpiarFormulario();
            lblMensaje.Text = "";
        }

        private void LimpiarFormulario()
        {
            hfIdPregunta.Value = "";
            txtDescripcion.Text = "";
            ddlActiva.SelectedValue = "true";

            RespuestasFormulario = CrearRespuestasIniciales();
            CargarRespuestas();

            gvPreguntas.SelectedIndex = -1;
            btnGuardar.Text = "Guardar pregunta";
        }

        protected void gvPreguntas_SelectedIndexChanged(
            object sender, EventArgs e)
        {
            try
            {
                int idPregunta = Convert.ToInt32(
                    gvPreguntas.SelectedDataKey.Value);

                Pregunta pregunta =
                    logica.ObtenerConRespuestas(idPregunta);

                if (pregunta == null)
                {
                    lblMensaje.Text = "No se encontró la pregunta.";
                    return;
                }

                hfIdPregunta.Value = pregunta.IdPregunta.ToString();
                txtDescripcion.Text = pregunta.Descripcion;

                ddlActiva.SelectedValue =
                    pregunta.Activa.ToString().ToLower();

                List<RespuestaFormulario> respuestas =
                    new List<RespuestaFormulario>();

                foreach (Respuesta respuesta in pregunta.Respuestas)
                {
                    respuestas.Add(new RespuestaFormulario
                    {
                        IdRespuesta = respuesta.IdRespuesta,
                        Descripcion = respuesta.Descripcion,
                        Correcta = respuesta.Correcta,
                        Activa = respuesta.Activa
                    });
                }

                while (respuestas.Count < 4)
                {
                    respuestas.Add(new RespuestaFormulario
                    {
                        IdRespuesta = 0,
                        Descripcion = "",
                        Correcta = false,
                        Activa = true
                    });
                }

                RespuestasFormulario = respuestas;
                CargarRespuestas();

                btnGuardar.Text = "Modificar pregunta";

                lblMensaje.Text =
                    "Modificando pregunta seleccionada.";
            }
            catch (Exception)
            {
                lblMensaje.Text =
                    "No fue posible cargar la pregunta seleccionada.";
            }
        }

        protected void gvPreguntas_RowDeleting(
            object sender, GridViewDeleteEventArgs e)
        {
            try
            {
                int idPregunta = Convert.ToInt32(
                    gvPreguntas.DataKeys[e.RowIndex].Value);

                logica.Eliminar(idPregunta);

                lblMensaje.Text =
                    "Pregunta eliminada correctamente.";

                LimpiarFormulario();
                CargarPreguntas();
            }
            catch (Exception)
            {
                lblMensaje.Text =
                    "No fue posible eliminar la pregunta. Puede estar utilizada en un examen.";
            }
        }

        protected void gvPreguntas_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "DesactivarPregunta")
            {
                try
                {
                    int idPregunta = Convert.ToInt32(e.CommandArgument);

                    logica.Desactivar(idPregunta);

                    lblMensaje.Text =
                        "Pregunta desactivada correctamente.";

                    LimpiarFormulario();
                    CargarPreguntas();
                }
                catch (Exception)
                {
                    lblMensaje.Text =
                        "No fue posible desactivar la pregunta.";
                }
            }
        }

        protected void btnVolver_Click(object sender, EventArgs e)
        {
            Response.Redirect("Inicio.aspx");
        }
    }
}
