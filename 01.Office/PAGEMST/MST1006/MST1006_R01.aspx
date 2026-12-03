<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="MST1006_R01.aspx.cs" Inherits="MST1006_R01" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="MST1006_R01.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:combo runat="server" Label="목표년도" ID="cmb_SYEAR" Field="SYEAR" GPCD="YEAR" REF01="-4" REF02="1" />
        <Its:combo runat="server" Label="작업장" ID="cmb_LINECD" Field="LINECD" GPCD="*LINECD" REF01="07" />
        <Its:combo runat="server" Label="공정" ID="cmb_EQMTP" Field="EQMTP" GPCD="*EQMTP" />
        <Its:combo runat="server" Label="라인" ID="cmb_EQMGROUP1" Field="EQMGROUP1" GPCD="*EQMGROUP1" />
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" runat="Server">
    <Its:div runat="server" Type="SplitLeft" LeftWidthPc="50">
        <Its:div runat="server" Type="SplitTop">
            <Its:label runat="server" Text="■ 라인별 목표" Bold="true" Margin="3px 0px 0px 10px" />
            <Its:button runat="server" Label="라인 일괄등록" ID="btn_OPEN_LINE_BATCH" Width="100" BackColor="CustomButton2" MarginTop="4" MarginRight="10" Float="right" />
        </Its:div>

        <Its:split runat="server" Type="Horizon" Resizeable="false" />

        <Its:div runat="server" Type="SplitDown">
            <Its:grid runat="server" ID="grid1" />
        </Its:div>
    </Its:div>

    <Its:split runat="server" Type="Vertical" />

    <Its:div runat="server" Type="SplitRight">
        <Its:div runat="server" Type="SplitTop">
            <Its:label runat="server" Text="■ 설비별 목표" Bold="true" Margin="3px 0px 0px 10px" />
            <Its:button runat="server" Label="설비 일괄등록" ID="btn_OPEN_EQM_BATCH" Width="100" BackColor="CustomButton2" MarginTop="4" MarginRight="10" Float="right" />
        </Its:div>

        <Its:split runat="server" Type="Horizon" Resizeable="false" />

        <Its:div runat="server" Type="SplitDown">
            <Its:grid runat="server" ID="grid2" />
        </Its:div>
    </Its:div>
</asp:Content>

<%-- POP --%>
<asp:Content ContentPlaceHolderID="CPH_POP" runat="server">
    <Its:pop runat="server" ID="pop_LINE_BATCH" Title="라인 목표 일괄등록" Width="720" Height="520">
        <Its:div runat="server" Type="SplitTop" TopHeightPc="91">
            <Its:div runat="server" Type="SplitTop" TopHeightPc="13">
                <div style="display: flex; align-items: center; margin: 8px 10px 0px 10px; padding: 4px 14px; background-color: #f3f6fa; border: 1px solid #d5e0ee; border-radius: 4px; font-size: 12px;">
                    <span style="font-weight: bold; color: #224488; margin-right: 20px; white-space: nowrap;">적용 대상 <span id="lbl_LINE_BATCH_CNT" style="color: #e53935; font-size: 14px;">0</span> / <span id="lbl_LINE_BATCH_TOT">0</span> 라인</span>
                    <Its:text runat="server" Label="목표 점유율(%)" ID="txt_LINE_BATCH_GOALRATE" Field="GOALRATE" LabelWidth="95" InputWidth="70" />
                    <Its:text runat="server" Label="년 목표 비가동시간(hr)" ID="txt_LINE_BATCH_GOALHR" Field="GOALHR" LabelWidth="140" InputWidth="70" />
                </div>
            </Its:div>
            <Its:split runat="server" Type="Horizon" Resizeable="false" />
            <Its:div runat="server" Type="SplitDown">
                <Its:grid runat="server" ID="grid_LINE_BATCH" />
            </Its:div>
        </Its:div>
        <Its:split runat="server" Type="Horizon" Resizeable="false" />
        <Its:div runat="server" Type="SplitDown">
            <Its:button runat="server" Label="닫기" ID="btn_CLOSE_LINE_BATCH" Float="right" MarginRight="10" MarginTop="8" />
            <Its:button runat="server" Label="저장" ID="btn_SAVE_LINE_BATCH" Float="right" MarginRight="6" MarginTop="8" BackColor="CustomButton" />
        </Its:div>
    </Its:pop>

    <Its:pop runat="server" ID="pop_EQM_BATCH" Title="설비 목표 일괄등록" Width="820" Height="620">
        <Its:div runat="server" Type="SplitTop" TopHeightPc="92">
            <Its:div runat="server" Type="SplitTop" TopHeightPc="11">
                <div style="display: flex; align-items: center; margin: 8px 10px 0px 10px; padding: 4px 14px; background-color: #f3f6fa; border: 1px solid #d5e0ee; border-radius: 4px; font-size: 12px;">
                    <span style="font-weight: bold; color: #224488; margin-right: 20px; white-space: nowrap;">적용 대상 <span id="lbl_EQM_BATCH_CNT" style="color: #e53935; font-size: 14px;">0</span> / <span id="lbl_EQM_BATCH_TOT">0</span> 대</span>
                    <Its:text runat="server" Label="목표 점유율(%)" ID="txt_EQM_BATCH_GOALRATE" Field="GOALRATE" LabelWidth="95" InputWidth="70" />
                </div>
            </Its:div>
            <Its:split runat="server" Type="Horizon" Resizeable="false" />
            <Its:div runat="server" Type="SplitDown">
                <Its:grid runat="server" ID="grid_EQM_BATCH" />
            </Its:div>
        </Its:div>
        <Its:split runat="server" Type="Horizon" Resizeable="false" />
        <Its:div runat="server" Type="SplitDown">
            <Its:button runat="server" Label="닫기" ID="btn_CLOSE_EQM_BATCH" Float="right" MarginRight="10" MarginTop="8" />
            <Its:button runat="server" Label="저장" ID="btn_SAVE_EQM_BATCH" Float="right" MarginRight="6" MarginTop="8" BackColor="CustomButton" />
        </Its:div>
    </Its:pop>
</asp:Content>
