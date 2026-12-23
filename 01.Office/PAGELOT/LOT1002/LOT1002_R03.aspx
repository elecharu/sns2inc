<%-- 'CodeFile', 'Inherits' --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true"
    CodeFile="LOT1002_R03.aspx.cs" Inherits="LOT1002_R03" %>

<%-- HEAD 'src' --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" Runat="Server">
    <script type="text/javascript" src="LOT1002_R03.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH PANEL --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:dateRange runat="server" Label="조회기간" FieldFrom="SDATE" FieldTo="EDATE" ID="dr_DATE" />
        <Its:combo runat="server" Label="출고창고" ID="cmb_WARECD" Field="WARECD" GPCD="*WARECD_FAC2_ALL" />
        <Its:combo runat="server" Label="입고창고" ID="cmb_S_INWARE" Field="INWARE" GPCD="*WARECD_FAC2_ALL" />
        <Its:combo runat="server" Label="품목유형" ID="cmb_ITEMCG" Field="ITEMCG" GPCD="*DM100" />
        <Its:combo runat="server" Label="공장" ID="cmb_FACTORYCD" Field="FACTORYCD" GPCD="FACTORYCD" InputWidth="120"/>
        <Its:find runat="server" Label="품목" ID="find_ITEMID" Field="ITEMID" GPCD="ITEMID" />
        <Its:button runat="server" Label="이동 삭제" BackColor="CustomButton3" ID="btn_DELETE" />
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" runat="Server">
    <Its:tab runat="server" ID="tab1">
        <%-- 이동등록 --%>
        <Its:div runat="server" Type="SplitSingle" TabTitle="이동등록">
            <Its:div runat="server" Type="SplitTop" TopHeightPc="50">
                <Its:grid runat="server" ID="grid1"/>
            </Its:div>
            <Its:split runat="server" Type="Horizon"/>
            <Its:div runat="server" Type="SplitDown">
                <Its:div runat="server" Type="SplitTop" BackColor="AddPanel">
                    <Its:date runat="server" Label="이동일자" ID="date_MOVEDATE" Required="true"/>
                    <Its:combo runat="server" Label="입고창고" ID="cmb_INWARE" Field="INWARE" GPCD="WARECD_FAC2_ALL" Required="true" />
                    <Its:button runat="server" Label="창고이동 등록" ID="btn_MOVE" Width="100" Margin_Left="120px" BackColor="CustomButton2" />
                </Its:div>
                <Its:split runat="server" Type="Horizon" Resizeable="false" />
                <Its:div runat="server" Type="SplitDown">
                    <Its:grid runat="server" ID="grid2"  />
                </Its:div>
            </Its:div>
        </Its:div>

        <%-- 수불내역 (이 화면 등록분 조회·수량 수정·삭제) --%>
        <Its:div runat="server" Type="SplitSingle" TabTitle="수불내역">
            <Its:grid runat="server" ID="grid3"/>
        </Its:div>
    </Its:tab>
</asp:Content>

<%-- POP --%>
<asp:Content ContentPlaceHolderID="CPH_POP" runat="server">

</asp:Content>
