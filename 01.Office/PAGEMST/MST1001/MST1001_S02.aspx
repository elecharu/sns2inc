<%-- 'CodeFile', 'Inherits' --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true"
    CodeFile="MST1001_S02.aspx.cs" Inherits="MST1001_S02" %>

<%-- HEAD 'src' --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" Runat="Server">
    <script type="text/javascript" src="MST1001_S02.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" Runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:combo runat="server" Label="공장" ID="cmb_FACTORYCD" Field="FACTORYCD" GPCD="FACTORYCD" InputWidth="120"/>
        <Its:combo runat="server" Label="품목유형" ID="cmb_ITEMCG" Field="ITEMCG" GPCD="*DM100" Value="DM100300"/>
        <Its:find runat="server" Label="품목코드" ID="sdiv1_find_ITEMID" GPCD="ITEMID" Field="ITEMID" />
        <Its:check runat="server" Label="종료여부" Field="ENDYN" ID="chk_ENDYN" Value="false"/>
        <%-- 오른쪽 BOM 줄 색 (프로시저 BACKGROUND 와 같은 색) 2026-12-08 --%>
        <Its:label runat="server" Text="선택 품목" BackColorHex="Honeydew" Align="center" MarginLeft="20"/>
        <Its:label runat="server" Text="최상위 품목 (더 올라갈 상위 없음)" BackColorHex="LemonChiffon" Align="center" MarginLeft="5"/>
        <Its:label runat="server" Text="품목코드의 [−]/[+] 를 누르면 접기/펴기" ForeColorHex="Gray" MarginLeft="10"/>
    </Its:div>

</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" Runat="Server">
    <Its:div runat="server" Type="SplitLeft" LeftWidthPc="30">
       <Its:grid runat="server" ID="grid1" />
    </Its:div>

    <Its:split runat="server" Type="Vertical"/>

    <Its:div runat="server" Type="SplitRight">
       <Its:grid runat="server" ID="grid2" />
    </Its:div>
</asp:Content>
