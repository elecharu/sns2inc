<%-- 품질관리 ▶ SPC 관리항목 검사값 조회 (위 = SPC 관리항목 요약, 아래 = 고른 항목의 검사값. 시료 = X1~Xn 열) --%>

<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="TQM4001_S02.aspx.cs" Inherits="TQM4001_S02" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="TQM4001_S02.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:dateRange runat="server" Label="검사일자" ID="dateR_TQMDATE" FieldFrom="SDATE" FieldTo="EDATE" />
        <Its:combo runat="server" Label="공장" ID="cmb_FACTORYCD" Field="FACTORYCD" GPCD="FACTORYCD" InputWidth="120" Hidden="true"/>   <%-- 숨김: 언제나 2공장(07, JS Load). 품목 find 를 2공장 품목으로 거르는 데만 쓴다 --%>
        <Its:find runat="server" Label="품목" ID="find_ITEMID" Field="ITEMID" GPCD="ITEMID" NameWidth="150" />
        <Its:check runat="server" Label="관리한계 이탈만" ID="chk_OUTONLY" Field="OUTONLY" Value="N" />   <%-- 툴팁(규칙 상세)은 JS Load 에서 --%>
        <Its:check runat="server" Label="규격 NG만" ID="chk_NGONLY" Field="NGONLY" Value="N" />
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" runat="Server">
    <Its:div runat="server" Type="SplitTop" TopHeightPc="45">
        <Its:grid runat="server" ID="grid_ITEM" />
    </Its:div>
    <Its:split runat="server" Type="Horizon" />
    <Its:div runat="server" Type="SplitDown">
        <Its:grid runat="server" ID="grid_VALUE" />
    </Its:div>
</asp:Content>
