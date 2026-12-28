<%-- 생산관리 ▶ 생산실적수정 --%>

<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="PRD2002_R01.aspx.cs" Inherits="PRD2002_R01" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="PRD2002_R01.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:dateRange runat="server" Label="생산일자" ID="dateR_WORKDATE" FieldFrom="SDATE" FieldTo="EDATE" />
        <Its:combo runat="server" Label="작업장" ID="cmb_LINECD" Field="LINECD" GPCD="*LINECD" REF01="07" />
        <Its:combo runat="server" Label="공정" ID="cmb_PRCCD" Field="PRCCD" GPCD="*PRCCD_LINE" />
        <Its:combo runat="server" Label="라인" ID="cmb_EQMCD" Field="EQMCD" GPCD="*EQMCD_LINE" />
        <Its:combo runat="server" Label="공장" ID="cmb_FACTORYCD" Field="FACTORYCD" GPCD="FACTORYCD" InputWidth="120"/>
        <Its:find runat="server" Label="품목" ID="find_ITEMID" Field="ITEMID" GPCD="ITEMID" NameWidth="150" />
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" runat="Server">
    <%-- 생산실적 목록 --%>
    <Its:div runat="server" Type="SplitTop" TopHeightPc="40">
        <Its:grid runat="server" ID="grid_RST" />
    </Its:div>

    <Its:split runat="server" Type="Horizon" />

    <Its:div runat="server" Type="SplitDown">
        <%-- 왼쪽: 공정완성실적 (수정 항목) --%>
        <Its:div runat="server" Type="SplitLeft" LeftWidthPc="30">
            <Its:div runat="server" Type="SplitTop">
                <Its:label runat="server" Text="■ 공정완성실적" Bold="true" MarginLeft="10" />
            </Its:div>

            <Its:split runat="server" Type="Horizon" Resizeable="false" />

            <Its:div runat="server" Type="SplitDown">
                <Its:div runat="server" Type="SearchPanel" ID="ddiv1">
                    <Its:date runat="server" Label="작업일" ID="date_WORKDATE" Field="NEWWORKDATE" />
                    <Its:newline runat="server" />
                    <Its:combo runat="server" Label="생산설비" ID="cmb_NEWEQMCD" Field="NEWEQMCD" GPCD="EQMCD_LINE" />
                    <Its:newline runat="server" />
                    <Its:num runat="server" Label="양품수량" ID="num_GOODQTY" Field="GOODQTY" DecimalPoint="0" InputWidth="112" />
                    <Its:newline runat="server" />
                    <Its:display runat="server" Label="불량수량" ID="dsp_BADQTY" />
                    <Its:newline runat="server" />
                    <Its:display runat="server" Label="생산수량" ID="dsp_SUMQTY" />
                    <Its:newline runat="server" />
                    <Its:button runat="server" Label="저장" ID="btn_SAVE" MarginLeft="95" MarginTop="10" BackColor="CustomButton" />
                </Its:div>
            </Its:div>
        </Its:div>

        <Its:split runat="server" Type="Vertical" />

        <%-- 오른쪽: 불량 / 비가동 / 작업자 / 소요자재 --%>
        <Its:div runat="server" Type="SplitRight">
            <Its:tab runat="server" ID="tab1">
                <Its:div runat="server" Type="SplitSingle" TabTitle="불량">
                    <Its:div runat="server" Type="SplitTop">
                        <Its:button runat="server" Label="신규" ID="btn_BAD_ADD" MarginLeft="10" MarginTop="3" />
                        <Its:button runat="server" Label="삭제" ID="btn_BAD_DEL" MarginLeft="5" MarginTop="3" />
                        <Its:label runat="server" Text="※ 불량 합계 + 양품수량 = 생산수량. 저장 버튼으로 한 번에 반영됩니다." MarginLeft="15" />
                    </Its:div>
                    <Its:split runat="server" Type="Horizon" Resizeable="false" />
                    <Its:div runat="server" Type="SplitDown">
                        <Its:grid runat="server" ID="grid_BAD" />
                    </Its:div>
                </Its:div>
                <Its:div runat="server" Type="SplitSingle" TabTitle="비가동">
                    <Its:div runat="server" Type="SplitTop">
                        <Its:button runat="server" Label="신규" ID="btn_NON_ADD" MarginLeft="10" MarginTop="3" />
                        <Its:button runat="server" Label="삭제" ID="btn_NON_DEL" MarginLeft="5" MarginTop="3" />
                        <Its:label runat="server" Text="※ 시작·종료일시는 yyyy-MM-dd HH:mm 형식으로 입력합니다." MarginLeft="15" />
                    </Its:div>
                    <Its:split runat="server" Type="Horizon" Resizeable="false" />
                    <Its:div runat="server" Type="SplitDown">
                        <Its:grid runat="server" ID="grid_NON" />
                    </Its:div>
                </Its:div>
                <Its:div runat="server" Type="SplitSingle" TabTitle="작업자">
                    <Its:grid runat="server" ID="grid_EMP" />
                </Its:div>
                <Its:div runat="server" Type="SplitSingle" TabTitle="소요자재">
                    <Its:grid runat="server" ID="grid_USE" />
                </Its:div>
            </Its:tab>
        </Its:div>
    </Its:div>
</asp:Content>
