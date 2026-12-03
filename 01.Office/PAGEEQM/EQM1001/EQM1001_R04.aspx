<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="EQM1001_R04.aspx.cs" Inherits="EQM1001_R04" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="EQM1001_R04.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH PANEL --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:combo runat="server" Label="조회년도" ID="cmb_SYEAR" Field="SYEAR" GPCD="YEAR" REF01="-4" REF02="0" LabelWidth="60" />
        <Its:combo runat="server" Label="작업장" ID="cmb_LINECD" Field="LINECD" GPCD="*LINECD" REF01="07" MarginLeft="10" LabelWidth="50" />
        <Its:combo runat="server" Label="공정" ID="cmb_EQMTP" Field="EQMTP" GPCD="*EQMTP" InputWidth="70" MarginLeft="10" LabelWidth="40" />
        <Its:combo runat="server" Label="라인" ID="cmb_EQMGROUP1" Field="EQMGROUP1" GPCD="*EQMGROUP1" InputWidth="70" MarginLeft="10" LabelWidth="40" />
        <Its:find runat="server" Label="설비" ID="find_EQMCD" Field="EQMCD" GPCD="EQMCD" MarginLeft="10" LabelWidth="38" InputWidth="80" NameWidth="120" />
        <Its:find runat="server" Label="점검자" ID="find_EMPCD" Field="EMPCD" GPCD="EMPCD" MarginLeft="10" LabelWidth="50" InputWidth="80" NameWidth="90" />
    </Its:div>
</asp:Content>


<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" runat="Server">
    <Its:div runat="server" Type="SplitSingle">
        <Its:grid runat="server" ID="grid1" />   
    </Its:div>
</asp:Content>


<%-- POP --%>
<asp:Content ContentPlaceHolderID="CPH_POP" runat="server">
    <Its:pop runat="server" ID="pop1" Title="정기점검 등록" Type="add" Width="1100" Height="420">
        <Its:div runat="server" Type="SplitTop" ID="pdiv1">
            <Its:find runat="server" Label="설비코드" ID="pop1_find_EQMCD" Field="EQMCD" GPCD="EQMCD" LabelWidth="70" InputWidth="90" NameWidth="175" ReadOnly="true" />
            <Its:date runat="server" Label="점검일자" ID="pop1_date_BASEDATE" Field="BASEDATE" LabelWidth="70" InputWidth="284" />
            <Its:find runat="server" Label="점검자" ID="pop1_find_EMPCD" Field="EMPCD" GPCD="EMPCD" LabelWidth="70" InputWidth="90" NameWidth="175" />
            <Its:text runat="server" Label="REV키" ID="pop1_txt_REVCD" Field="REVCD" Hidden="true"/>
            <Its:text runat="server" Label="그룹계획키" ID="pop1_txt_GRPREVCD" Field="GRPREVCD" Hidden="true"/>
            <Its:newline runat="server" />
            <Its:textarea runat="server" Label="문제점" ID="pop1_txtarea_PROBLEM" Field="PROBLEM" LabelWidth="70" InputWidth="463" InputHeight="90" />
            <Its:textarea runat="server" Label="조치사항" ID="pop1_txtarea_SOLUTION" Field="SOLUTION" LabelWidth="70" InputWidth="463" InputHeight="90" />
            <Its:text runat="server" Label="년월" ID="txt_YYYYMM" Field="YYYYMM" Hidden="true"/>
        </Its:div>

        <Its:split runat="server" Type="Horizon" Resizeable="false"/>

        <Its:div runat="server" Type="SplitDown" ID="pdiv2"  >
            <Its:grid runat="server" ID="grid2"/>
        </Its:div> 
    </Its:pop>

    <Its:pop runat="server" ID="pop2" Title="정기점검 수정" Type="add" Width="1100" Height="420">
        <Its:div runat="server" Type="SplitTop" ID="pdiv3">
            <Its:find runat="server" Label="설비코드" ID="pop2_find_EQMCD" Field="EQMCD" GPCD="EQMCD" LabelWidth="70" InputWidth="90" NameWidth="175" ReadOnly="true" />
            <Its:date runat="server" Label="점검일자" ID="pop2_date_BASEDATE" Field="BASEDATE" LabelWidth="70" InputWidth="284" />
            <Its:find runat="server" Label="점검자" ID="pop2_find_EMPCD" Field="EMPCD" GPCD="EMPCD" LabelWidth="70" InputWidth="90" NameWidth="175" />
            <Its:newline runat="server" />
            <Its:textarea runat="server" Label="문제점" ID="pop2_txtarea_PROBLEM" Field="PROBLEM" LabelWidth="70" InputWidth="463" InputHeight="90" />
            <Its:textarea runat="server" Label="조치사항" ID="pop2_txtarea_SOLUTION" Field="SOLUTION" LabelWidth="70" InputWidth="463" InputHeight="90" />
            <Its:newline runat="server" />
            <Its:button runat="server" Label="점검삭제" ID="pop2_btn_DELETE_CHKRSTEQM" BackColor="CustomButton3" Float="right" MarginRight="6"/>
            <Its:newline runat="server" />
            <Its:text runat="server" Label="년월" ID="pop2_txt_YYYYMM" Field="YYYYMM" Hidden="true"/>
            <Its:text runat="server" Label="점검키" ID="pop2_txt_CHKRSTKEY" Field="CHKRSTKEY" Hidden="true"/>
        </Its:div>

        <Its:split runat="server" Type="Horizon" Resizeable="false"/>

        <Its:div runat="server" Type="SplitDown" ID="Div2"  >              
            <Its:grid runat="server" ID="grid3"/>               
        </Its:div>         
    </Its:pop>
</asp:Content>