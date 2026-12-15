<%-- 기준관리 ▶ 기준관리 ▷ 생산설비정보 --%>

<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="MST1002_R06.aspx.cs" Inherits="MST1002_R06" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="MST1002_R06.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" Runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:combo runat="server" Label="공장" Field="FACTORYCD"  GPCD="*FACTORYCD" LabelWidth="40" InputWidth="100" Value="07"/>
        <Its:combo runat="server" Label="작업장" ID="cmb_LINECD" Field="LINECD" GPCD="*LINECD" REF01="07" LabelWidth="50"/>
        <Its:combo runat="server" Label="설비구분" ID="cmb_EQMTP" Field="EQMTP" GPCD="*EQMTP" LabelWidth="60" InputWidth="100" />
        <Its:combo runat="server" Label="설비대분류" ID="cmb_EQMGROUP1" Field="EQMGROUP1" GPCD="*EQMGROUP1" LabelWidth="70" InputWidth="100" />
<%--        <Its:combo runat="server" Label="설비중분류" Field="EQMGROUP2" GPCD="*FM114" InputWidth="100" REF10="07"/>
        <Its:combo runat="server" Label="설비소분류" Field="EQMGROUP3" GPCD="*FM115" InputWidth="100" REF10="07"/>--%>
        <Its:combo runat="server" Label="설비등급구분" Field="EQMGRADE" GPCD="*FM110" LabelWidth="80" InputWidth="100" />
        <Its:combo runat="server" Label="설비상태구분" Field="EQMSTT" GPCD="*FM111" LabelWidth="80" InputWidth="100" />
        <Its:check runat="server" Label="사용여부" Field="USEYN" Value="Y" MarginLeft="5"/>
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" Runat="Server">
    <Its:div runat="server" Type="SplitSingle" TopHeightPc="70">
        <Its:grid runat="server" ID="grid1" />
    </Its:div>
</asp:Content>