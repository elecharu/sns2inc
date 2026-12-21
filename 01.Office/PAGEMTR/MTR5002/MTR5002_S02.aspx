<%-- 'CodeFile', 'Inherits' --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" 
    CodeFile="MTR5002_S02.aspx.cs" Inherits="MTR5002_S02" %>

<%-- HEAD 'src' --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" Runat="Server">
    <script type="text/javascript" src="MTR5002_S02.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" Runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <%-- 2026-12-21 1공장 자재이동조회를 2공장용으로 이식. 창고는 2공장 사용 창고 전체, 공장 콤보는 품목 찾기의 법인·공장 조건용 --%>
        <Its:combo runat="server" Label="공장" ID="sdiv1_combo_FACTORYCD" Field="FACTORYCD" GPCD="*FACTORYCD" InputWidth="120"/>
        <Its:find runat="server" Label="품목" Field="ITEMID" ID="sdiv1_find_ITEMID" InputWidth="120" NameWidth="120" GPCD="ITEMID" LabelWidth="91"/>
        <Its:text runat="server" Label="LOT번호(*)" Field="LOTKEY" ID="txt_LOTKEY"/>
        <Its:text runat="server" Label="관리번호(*)" Field="KEYWORD" ID="sdiv1_text_KEYWORD"/>
        <Its:newline runat="server" />
        <Its:dateRange runat="server" Label="조회일자" ID="dr_DATE" FieldFrom="SDATE" FieldTo="EDATE"/>
        <Its:combo runat="server" Field="FWARECD" Label="출고창고" GPCD="*WARECD_FAC2_ALL" ID="sdiv1_combo_FWARECD"/>
        <Its:combo runat="server" Field="TWARECD" Label="입고창고" GPCD="*WARECD_FAC2_ALL" ID="sdiv1_combo_TWARECD"/>
        <Its:combo runat="server" Field="MOVETP" Label="이동유형" GPCD="*INTP" ID="sdiv1_combo_MOVETP"/>
        <Its:combo runat="server" Label="품목유형" Field="ITEMCG" ID="sdiv1_combo_ITEMCG" GPCD="*DM100" />
        <Its:text runat="server" Label="HEAT번호(*)" Field="HEATNO" ID="sdiv1_text_HEATNO"/>
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" Runat="Server">
    <Its:tab runat="server" ID="tab1">
        <Its:div runat="server" Type="SplitSingle" TabTitle="이동조회" >
            <Its:div runat="server" Type="SplitLeft" ID="div1" LeftWidthPc="70">
                <Its:grid runat="server" ID="grid1" />
            </Its:div>
            <Its:split runat="server" Type="Vertical" />
            <Its:div runat="server" Type="SplitRight" ID="div2">  
                <Its:grid runat="server" ID="grid2" />
            </Its:div>      
        </Its:div>
        <Its:div runat="server" Type="SplitSingle" TabTitle="이동조회[상세]">
            <Its:grid runat="server" ID="grid3" />
        </Its:div>
    </Its:tab>
</asp:Content>