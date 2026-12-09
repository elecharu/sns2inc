<%-- PRD7001_S01: 생산관리 ▶ 생산팀 소모품 발주대비 입고조회 (2026-12-09) --%>
<%-- 발주 품목 1건 = 1줄. 발주 조건은 현장 소모품 입고등록(TML1030_R01)과 같다 --%>

<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="PRD7001_S01.aspx.cs" Inherits="PRD7001_S01" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="PRD7001_S01.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH PANEL --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:dateRange runat="server" Label="발주일자" ID="dateR" FieldFrom="SDATE" FieldTo="EDATE" />
        <Its:find runat="server" Label="업체" ID="find_CUSTCD" Field="CUSTCD" GPCD="CUSTCD_OSC" InputWidth="60" NameWidth="190" />
        <Its:text runat="server" Label="소모품" ID="txt_KEYWORD" Field="KEYWORD" InputWidth="200" MaxLength="100" />   <%-- 소모품코드·이름·규격 --%>
        <Its:check runat="server" Label="미입고만" ID="chk_REMAINYN" Field="REMAINYN" Value="N" />   <%-- 툴팁(규칙 상세)은 JS Load 에서 --%>
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" runat="Server">
    <Its:div runat="server" Type="SplitSingle">
        <Its:grid runat="server" ID="grid1" />
    </Its:div>
</asp:Content>
