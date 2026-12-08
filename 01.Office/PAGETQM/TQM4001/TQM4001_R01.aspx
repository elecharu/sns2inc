<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="TQM4001_R01.aspx.cs" Inherits="TQM4001_R01" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="TQM4001_R01.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:combo runat="server" Label="품목유형" GPCD="*DM100" Field="ITEMCG" />
        <Its:combo runat="server" Label="공장" ID="cmb_FACTORYCD" Field="FACTORYCD" GPCD="FACTORYCD" InputWidth="120" Hidden="true"/>   <%-- 숨김: 언제나 2공장(07, JS Load) --%>
        <Its:find runat="server" Label="품목" ID="sdiv1_find_ITEMID" GPCD="ITEMID" Field="ITEMID" InputWidth="130" />
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" runat="Server">
    <Its:div runat="server" Type="SplitLeft" LeftWidthPc="12">
        <Its:grid runat="server" ID="grid1" />
    </Its:div>
    <Its:split runat="server" Type="Vertical" Resizeable="false"/>
    <Its:div runat="server" Type="SplitRight">
        <Its:div runat="server" Type="SplitTop" TopHeightPc="50">
            <Its:div runat="server" Type="SplitTop" TopHeightPc="8">
                <Its:button runat="server" Label="SPC관리항목 저장" ID="btn_SAVE_SPC" BackColor="CustomButton2" MarginTop="4" MarginLeft="10"/>   <%-- 2026-12-08 등록/삭제 버튼 합침: SPC관리 칸 체크/해제한 줄만 저장 --%>
            </Its:div>

            <Its:split runat="server" Type="Horizon" Resizeable="false" />

            <Its:div runat="server" Type="SplitDown">
                <Its:grid runat="server" ID="grid2" />
            </Its:div>
        </Its:div>
        <Its:split runat="server" Type="Horizon" />
        <Its:div runat="server" Type="SplitDown">
            <Its:div runat="server" Type="SplitTop" TopHeightPc="8">
                <Its:button runat="server" Label="CPK,PPK 저장" ID="btn_SAVE_CPKPPK" BackColor="CustomButton2" MarginTop="4" MarginLeft="10"/>   <%-- 2026-12-08 삭제 버튼 합침: 체크한 줄 저장, 해제한 줄 삭제 --%>
            </Its:div>

            <Its:split runat="server" Type="Horizon" Resizeable="false" />

            <Its:div runat="server" Type="SplitDown">
                <Its:grid runat="server" ID="grid3" />
            </Its:div>
        </Its:div>
    </Its:div>
</asp:Content>
