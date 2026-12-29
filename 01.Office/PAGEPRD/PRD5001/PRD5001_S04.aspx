<%-- 생산관리 ▶ 자주검사 품질현황 (자주검사 측정 데이터 집계: 라인별 합격률 + 불합격 검사항목 순위) --%>

<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="PRD5001_S04.aspx.cs" Inherits="PRD5001_S04" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="PRD5001_S04.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:dateRange runat="server" Label="검사일자" ID="dateR_TQMDATE" FieldFrom="SDATE" FieldTo="EDATE" />
        <Its:combo runat="server" Label="작업장" ID="cmb_LINECD" Field="LINECD" GPCD="*LINECD" REF01="07" />
        <Its:combo runat="server" Label="공정" ID="cmb_PRCCD" Field="PRCCD" GPCD="*PRCCD_LINE" />
        <Its:combo runat="server" Label="라인" ID="cmb_EQMCD" Field="EQMCD" GPCD="*EQMCD_LINE" />
        <Its:combo runat="server" Label="공장" ID="cmb_FACTORYCD" Field="FACTORYCD" GPCD="FACTORYCD" InputWidth="120" Hidden="true"/>   <%-- 숨김: 언제나 2공장(07, JS Load). 품목 find 를 2공장 품목으로 거르는 데만 쓴다 --%>
        <Its:find runat="server" Label="품목" ID="find_ITEMID" Field="ITEMID" GPCD="ITEMID" NameWidth="150" />
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" runat="Server">
    <%-- 라인별 현황 --%>
    <Its:div runat="server" Type="SplitTop" TopHeightPc="50">
        <Its:div runat="server" Type="SplitTop">
            <Its:label runat="server" Text="■ 라인별 현황" Bold="true" MarginLeft="10" />
        </Its:div>

        <Its:split runat="server" Type="Horizon" Resizeable="false" />

        <Its:div runat="server" Type="SplitDown">
            <Its:grid runat="server" ID="grid_LINE" />
        </Its:div>
    </Its:div>

    <Its:split runat="server" Type="Horizon" />

    <%-- 불합격 검사항목 순위 --%>
    <Its:div runat="server" Type="SplitDown">
        <Its:div runat="server" Type="SplitTop">
            <Its:label runat="server" Text="■ 불합격 검사항목 순위" Bold="true" MarginLeft="10" />
        </Its:div>

        <Its:split runat="server" Type="Horizon" Resizeable="false" />

        <Its:div runat="server" Type="SplitDown">
            <Its:grid runat="server" ID="grid_NG" />
        </Its:div>
    </Its:div>
</asp:Content>