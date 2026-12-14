
<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Historial.aspx.cs" Inherits="Examen.CapaPresentacion.Historial" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Historial de exámenes</title>
    <link href="../css/Estilos.css" rel="stylesheet" />
</head>
<body class="pagina-roles">
    <form id="form1" runat="server">
        <main class="contenedor-roles">
            <section class="tarjeta-roles">

                <header class="encabezado-roles">
                    <h1>Historial de exámenes</h1>
                    <p>Consulta los resultados de los exámenes realizados.</p>
                </header>

                <asp:Label ID="lblMensaje" runat="server"
                    CssClass="mensaje-roles" />

                <section class="seccion-tabla">
                    <div class="tabla-roles-contenedor">
                        <asp:GridView ID="gvHistorial" runat="server"
                            AutoGenerateColumns="False"
                            CssClass="tabla-roles"
                            GridLines="None"
                            Width="100%"
                            EmptyDataText="Todavía no hay exámenes registrados.">

                            <Columns>
                                <asp:BoundField DataField="IdExamen"
                                    HeaderText="N.º de examen" />
    
                                <asp:BoundField DataField="Correo"
                                    HeaderText="Correo del estudiante" />
    
                                <asp:BoundField DataField="FechaInicio"
                                    HeaderText="Fecha de inicio"
                                    DataFormatString="{0:dd/MM/yyyy HH:mm}" />
    
                                <asp:BoundField DataField="FechaFinalizacion"
                                    HeaderText="Fecha de finalización"
                                    DataFormatString="{0:dd/MM/yyyy HH:mm}" />
    
                                <asp:BoundField DataField="Nota"
                                    HeaderText="Nota"
                                    DataFormatString="{0:0.00}" />
    
                                <asp:BoundField DataField="Estado"
                                    HeaderText="Estado" />
    
                                <asp:BoundField DataField="TotalPreguntas"
                                    HeaderText="Total" />
    
                                <asp:BoundField DataField="Correctas"
                                    HeaderText="Correctas" />

                                <asp:BoundField DataField="Incorrectas"
                                    HeaderText="Incorrectas" />
                            </Columns>
                        </asp:GridView>
                    </div>
                </section>

                <div class="acciones-volver">
                    <asp:Button ID="btnVolver" runat="server"
                        Text="Volver al inicio"
                        CssClass="boton-roles boton-volver"
                        OnClick="btnVolver_Click"
                        CausesValidation="false" />
                </div>

            </section>
        </main>
    </form>
</body>
</html>
