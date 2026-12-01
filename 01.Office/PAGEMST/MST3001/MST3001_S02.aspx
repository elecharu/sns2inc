<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="MST3001_S02.aspx.cs" Inherits="MST3001_S02" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="MST3001_S02.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" Runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:dateRange runat="server" Label="불출일자" ID="sdiv1_date_RELEASEDATE" FieldFrom="SDATE" FieldTo="EDATE" />
        <Its:combo runat="server" Label="라인" ID="sdiv1_combo_EQMCD" Field="EQMCD" GPCD="*OSCCONSUM_EQMCD" REF01="07" InputWidth="160" />
        <%-- 불출 상태 색: 불출 = 연노랑, 수령 = 초록, 수령확정 = 하늘색 (MST3001_R06 수령확정 화면과 같은 수령·확정 색) --%>
        <Its:label runat="server" Text="불출" BackColorHex="#FFF2CC" Width="70" Align="center" MarginLeft="20"/>
        <Its:label runat="server" Text="수령" BackColorHex="Green" ForeColorHex="White" Width="70" Align="center" MarginLeft="5"/>
        <Its:label runat="server" Text="수령확정" BackColorHex="SkyBlue" Width="70" Align="center" MarginLeft="5"/>
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" Runat="Server">
    <Its:div runat="server" Type="SplitSingle">
        <Its:grid runat="server" ID="grid1" />
    </Its:div>
</asp:Content>
