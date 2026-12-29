<%-- SAL3002_R02: 영업관리 ▶ 출하삭제 (현장 TML5000_R01 출하내역삭제 탭과 같은 기준) --%>

<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="SAL3002_R02.aspx.cs" Inherits="SAL3002_R02" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="SAL3002_R02.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:dateRange runat="server" Label="출하일자" ID="dr_DATE" FieldFrom="SDATE" FieldTo="EDATE" />
        <Its:find runat="server" Label="납품처" ID="find_CUSTCD" Field="CUSTCD" GPCD="CUSTCD" />
        <Its:text runat="server" Label="출하번호" ID="txt_INVOICEKEY" Field="INVOICEKEY" />
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" runat="Server">
    <Its:div runat="server" Type="SplitTop" TopHeightPc="45">
        <Its:div runat="server" Type="SplitTop">
            <Its:label runat="server" Text="■ 출하번호 (납품처별 묶음)" Bold="true" Margin="2px 0px 0px 10px"/>
            <Its:button runat="server" Label="출하 삭제" ID="btn_DEL_SALOUT" BackColor="CustomButton2" MarginTop="5" MarginBottom="5" MarginLeft="50" />
        </Its:div>
        <Its:split runat="server" Type="Horizon" Resizeable="false" />
        <Its:div runat="server" Type="SplitDown">
            <Its:grid runat="server" ID="grid_SALOUT" />
        </Its:div>
    </Its:div>

    <Its:split runat="server" Type="Horizon" Resizeable="false" />

    <Its:div runat="server" Type="SplitDown">
        <Its:div runat="server" Type="SplitTop">
            <Its:label runat="server" Text="■ 출하 LOT (체크한 LOT 만 삭제)" Bold="true" Margin="2px 0px 0px 10px"/>
            <Its:button runat="server" Label="LOT 삭제" ID="btn_DEL_SALOUTLOT" BackColor="CustomButton2" MarginTop="5" MarginBottom="5" MarginLeft="50" />
        </Its:div>
        <Its:split runat="server" Type="Horizon" Resizeable="false" />
        <Its:div runat="server" Type="SplitDown">
            <Its:grid runat="server" ID="grid_LOT" />
        </Its:div>
    </Its:div>
</asp:Content>