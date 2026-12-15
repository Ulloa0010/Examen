
<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Notafinal.aspx.cs" Inherits="Examen.CapaPresentacion.Notafinal" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Resultado del examen</title>
    <link href="../css/Estilos.css" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">

        <main class="resultado-container">

            <section class="resultado-card">

                <h1>Resultado del examen</h1>

                <p>Tu examen ha finalizado.</p>

                <div class="nota-container">
                    <span>Nota obtenida</span>
                    <asp:Label ID="lblNota" runat="server"
                        CssClass="nota-valor" Text="0"></asp:Label>
                </div>

                <div class="resultado-detalles">

                    <div class="detalle">
                        <span>Total de preguntas</span>
                        <asp:Label ID="lblTotal" runat="server" Text="0"></asp:Label>
                    </div>

                    <div class="detalle">
                        <span>Respuestas correctas</span>
                        <asp:Label ID="lblCorrectas" runat="server" Text="0"></asp:Label>
                    </div>

                    <div class="detalle">
                        <span>Respuestas incorrectas</span>
                        <asp:Label ID="lblIncorrectas" runat="server" Text="0"></asp:Label>
                    </div>

                </div>

                <asp:Label ID="lblResultado" runat="server"
                    CssClass="resultado-mensaje"></asp:Label>

                <section class="revision-container">
                    <h2>Revisión de respuestas</h2>
                    <p>Consulta las respuestas que seleccionaste y compáralas con las correctas.</p>
    
                    <asp:GridView ID="gvRevision" runat="server"
                        AutoGenerateColumns="False"
                        CssClass="tabla-revision"
                        EmptyDataText="No hay respuestas para mostrar."
                        GridLines="Horizontal">

                        <Columns>
                            <asp:BoundField DataField="IdPregunta"
                                HeaderText="N.º" />
            
                            <asp:BoundField DataField="Pregunta"
                                HeaderText="Pregunta" />
            
                            <asp:BoundField DataField="RespuestaSeleccionada"
                                HeaderText="Tu respuesta" />
            
                            <asp:BoundField DataField="RespuestaCorrecta"
                                HeaderText="Respuesta correcta" />
            
                            <asp:BoundField DataField="EstadoRespuesta"
                                HeaderText="Resultado" />
        
                        </Columns>
                    </asp:GridView>
                </section>

                <asp:Button ID="btnInicio" runat="server"
                    Text="Volver al inicio"
                    CssClass="btn-principal"
                    OnClick="btnInicio_Click" />

            </section>

        </main>

    </form>
</body>
</html>
