<%-- 기준관리 ▶ 기준관리 ▷ 공정라우팅 --%>

<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="MST1004_R01.aspx.cs" Inherits="MST1004_R01" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="MST1004_R01.js?ver=<%= BasePage.srcVersion %>"></script>
    <style>
        .emp-box { display: flex; flex-direction: column; gap: 14px; height: calc(100% - 28px); margin: -10px; padding: 16px; box-sizing: border-box; }
        .emp-search { display: flex; align-items: center; flex: 0 0 32px; white-space: nowrap; }
        .emp-search .ItsFind { margin: 0; }
        .emp-search .ItsFind_table > span { text-align: left; font-size: 13px; }
        .emp-search .ItsButton { margin: 0 0 0 auto !important; padding: 0; }
        .emp-search .ItsButton_table { height: 30px; line-height: 30px; padding: 0; border-color: #b9c0ca !important; border-radius: 4px; }
        .emp-search .ItsFind_box > input, .emp-search .ItsFind_box > input.ItsFind_name { height: 30px; font-size: 13px; }
        .emp-search .ItsFind_button { height: 30px; width: 30px; background-position: center !important; }
        .emp-grid { flex: 1; min-height: 0; }
        .emp-grid .ItsGrid { height: 100%; border: 1px solid #cdd9ec; box-sizing: border-box; font-size: 13px; }
        .emp-grid .wj-cell:not(.wj-header) { display: flex; align-items: center; justify-content: center; }
        .emp-grid .wj-cell input[type=checkbox] { position: static; margin: 0; vertical-align: middle; }
        .emp-grid .wj-cell.wj-state-selected, .emp-grid .wj-cell.itsgrid-selected-row { border: none; border-right: 1px solid rgba(70, 116, 185, 0.2); border-bottom: 1px solid rgba(70, 116, 185, 0.2); padding: 2px 3px !important; }
        .emp-grid .wj-cell.wj-header { line-height: 26px; }
        .emp-delay { display: flex; align-items: center; justify-content: space-between; flex: 0 0 56px; padding: 0 14px; box-sizing: border-box; background: #f5f7fb; border: 1px solid #dde3ec; border-radius: 4px; }
        .emp-delay .ItsNum { margin: 0; }
        .emp-delay .ItsNum_table > span { text-align: left; font-size: 13px; }
        .emp-delay .ItsNum_table > input { height: 30px; padding: 0 9px; font-size: 13px; }
        #pop1_ItsPopADD .ItsButton_table { background-color: #4774B9; border-color: #4774B9 !important; color: #fff; }
        #pop1_ItsPopADD .ItsButton_table:hover { background-color: #1C4F9D; color: #fff; }
    </style>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" Runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:find runat="server" Label="사원" Field="EMPCD" GPCD="EMPCD" REF01="44F30"/>
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" Runat="Server">
    <Its:div runat="server" Type="SplitSingle">
        <Its:grid runat="server" ID="grid1" />
    </Its:div>
</asp:Content>

<%-- POP --%>
<asp:Content ContentPlaceHolderID="CPH_POP" runat="server" ID="pdiv1">
    <Its:pop runat="server" ID="pop1" Type="add" Title="호출사원 등록" Width="520" Height="465">
        <div class="emp-box">
            <div class="emp-search" id="pdiv2">
                <Its:find runat="server" Label="사원" ID="find_EMPCD" GPCD="EMPCD" REF01="44F30" Field="EMPCD" LabelWidth="28" InputWidth="124" NameWidth="217"/>
                <Its:button runat="server" Label="조회" ID="btn_SEARCH" Width="82"/>
            </div>
            <div class="emp-grid">
                <Its:grid runat="server" ID="grid2" />
            </div>
            <div class="emp-delay" id="pdiv4">
                <Its:num runat="server" Label="호출도착 지연시간(분)" Field="DELAYMIN_ARRIVE" Value="0" LabelWidth="124" InputWidth="74"/>
                <Its:num runat="server" Label="수리종료 지연시간(분)" Field="DELAYMIN_REPAIR" Value="0" LabelWidth="124" InputWidth="74"/>
            </div>
        </div>
    </Its:pop>
</asp:Content>