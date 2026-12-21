<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="PRD4001_S01.aspx.cs" Inherits="PRD4001_S01" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="../../UserControl/ItsMssql.js?ver=<%= BasePage.srcVersion %>"></script>
    <script type="text/javascript" src="PRD4001_S01.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH PANEL --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <%-- 2026-11-30 창고: 2공장 사용 중인 창고 전체 (외주처 창고 포함, 공장 콤보와 상관없이) --%>
        <%-- 2026-12-03 창고 여러 개 선택 (값 = '창고,창고', '' = 전체) --%>
        <Its:combo runat="server" Label="창고" Field="WARECD" ID="sdiv1_find_WARECD" GPCD="*WARECD_FAC2_ALL" InputWidth="120" MultiSelect="true"/>
        <Its:text runat="server" Label="LOT번호(*)" Field="LOTKEY" ID="txt_LOTKEY"/>
        <%-- 2026-12-02 관리번호 → 키워드 (품목코드·품명·로트번호에 포함) --%>
        <Its:text runat="server" Label="키워드(*)" Field="KEYWORD" ID="sdiv1_text_KEYWORD"/>
        <Its:newline runat="server" />
        <Its:combo runat="server" Label="공장" ID="sdiv1_combo_FACTORYCD" Field="FACTORYCD" GPCD="*FACTORYCD" InputWidth="120"/>
        <Its:find runat="server" Label="품목" Field="ITEMID" ID="sdiv1_find_ITEMID" InputWidth="120" NameWidth="120" GPCD="ITEMID" LabelWidth="91"/>       
        <Its:combo runat="server" Label="품목유형" Field="ITEMCG" ID="sdiv1_find_ITEMCG" GPCD="*DM100" />
        <Its:label runat="server" Text="안전재고 미만" BackColor="HotPink" MarginLeft="20"/>
        <Its:check runat="server" Label="안전재고 미만 조회" Field="CONDITION" ID="sdiv1_check_CONDITION" Value="FALSE"/>
        <%-- 2026-12-20 사용여부: 전체('') / 사용중(N) / 사용종료(Y). 목록은 js 에서 채움, 기본 전체 --%>
        <Its:combo runat="server" Label="사용여부" Field="ENDYN" ID="sdiv1_combo_ENDYN" InputWidth="90"/>
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" runat="Server">
    <Its:div runat="server" Type="SplitLeft" LeftWidthPc="70">
        <Its:grid runat="server" ID="grid1" />
    </Its:div>
    <Its:split runat="server" Type="Vertical" />
    <Its:div runat="server" Type="SplitRight">
        <Its:grid runat="server" ID="grid2" />  
    </Its:div>
</asp:Content>