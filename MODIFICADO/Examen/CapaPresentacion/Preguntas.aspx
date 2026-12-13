
<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Preguntas.aspx.cs" Inherits="Examen.CapaPresentacion.Preguntas" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Examen</title>
    <link href="../css/Estilos.css" rel="stylesheet" />
</head>
<body class="pagina-examen">
    <form id="form1" runat="server" class="exam-form">

        <header class="exam-header">
            <h1>Examen</h1>
            <p class="exam-subtitle">
                Lee cuidadosamente cada pregunta y selecciona tu respuesta.
            </p>
        </header>

        <main>
            <section class="question-card">

                <asp:Label ID="lblProgreso" runat="server"
                    CssClass="section-title"
                    Text="Pregunta 1 de 1"></asp:Label>

                <asp:Label ID="lblPregunta" runat="server"
                    CssClass="question-text"
                    Text="Cargando pregunta..."></asp:Label>

            </section>

            <section class="answers-card">
                <h2 class="section-title">Selecciona una respuesta</h2>

                <asp:RadioButtonList ID="rblRespuestas" runat="server"
                    CssClass="answers-list">
                </asp:RadioButtonList>

                <asp:Label ID="lblMensaje" runat="server"></asp:Label>

                <div class="exam-actions">

                    <asp:Button ID="btnAnterior" runat="server"
                        Text="Anterior"
                        CssClass="exam-button exam-button-secondary"
                        OnClick="btnAnterior_Click" />

                    <asp:Button ID="btnSiguiente" runat="server"
                        Text="Siguiente"
                        CssClass="exam-button exam-button-primary"
                        OnClick="btnSiguiente_Click" />

                    <asp:Button ID="btnFinalizar" runat="server"
                        Text="Finalizar examen"
                        CssClass="exam-button exam-button-primary"
                        OnClick="btnFinalizar_Click"
                        OnClientClick="return confirm('¿Deseas finalizar el examen?');" />

                </div>

            </section>
        </main>

    </form>
</body>
</html>
