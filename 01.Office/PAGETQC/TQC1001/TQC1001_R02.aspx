<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="TQC1001_R02.aspx.cs" Inherits="TQC1001_R02" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script src="https://unpkg.com/xlsx@0.11.18/dist/xlsx.full.min.js"></script>    <%-- XLSX, XLS 엑셀 파일 읽기 --%>
    <script type="text/javascript" src="TQC1001_CODE.js?ver=<%= BasePage.srcVersion %>"></script>    <%-- 2026-12-17 검사기준 목록 관리 팝업 (R02·R03 공용) --%>
    <script type="text/javascript" src="TQC1001_R02.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <%-- 2026-12-17 자주검사(PRCTEST)만 관리. 검사구분은 js 에서 자주검사로 고정·수정 불가 (출하검사는 TQC1001_R03) --%>
        <Its:combo runat="server" Label="검사구분" GPCD="STDTP" Field="STDTP" ID="cmb_STDTP" InputWidth="100" />
        <Its:combo runat="server" Label="품목유형" GPCD="*DM100" Field="ITEMCG" />
        <Its:combo runat="server" Label="공장" ID="cmb_FACTORYCD" Field="FACTORYCD" GPCD="FACTORYCD" InputWidth="120"/>
        <Its:find runat="server" Label="품목" ID="sdiv1_find_ITEMID" GPCD="ITEMID" Field="ITEMID" InputWidth="130" />
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" runat="Server">
    <Its:div runat="server" Type="SplitTop" TopHeightPc="40">
        <%-- 2026-12-17 검사구분 그리드(grid1) 뺌 → 품목 그리드가 왼쪽 전체 --%>
        <Its:div runat="server" Type="SplitLeft" LeftWidthPc="50">
            <Its:grid runat="server" ID="grid2" />
        </Its:div>

        <Its:split runat="server" Type="Vertical" Resizeable="false" />

        <Its:div runat="server" Type="SplitRight">
            <Its:div runat="server" Type="SplitTop" TopHeightPc="10">
                <Its:label runat="server" Text="■ 리비전" Bold="true" Margin="3px 0px 0px 10px" />
                <Its:button runat="server" Label="리비전 추가" ID="btn_ADD_REV" BackColor="CustomButton2" MarginTop="4" MarginLeft="4" Hidden="true" />
                <Its:button runat="server" Label="리비전 갱신" ID="btn_RENEW_REV" BackColor="CustomButton" MarginTop="4" MarginLeft="4" />
                <Its:button runat="server" Label="리비전 저장" ID="btn_SAVE_REV" BackColor="CustomButton2" MarginTop="4" MarginLeft="4" />
                <Its:button runat="server" Label="리비전 삭제" ID="btn_DEL_REV" BackColor="CustomButton3" MarginTop="4" MarginLeft="4" />
            </Its:div>

            <Its:split runat="server" Type="Horizon" Resizeable="false" />

            <Its:div runat="server" Type="SplitDown">
                <Its:grid runat="server" ID="grid3" />
            </Its:div>
        </Its:div>
    </Its:div>

    <Its:split runat="server" Type="Horizon" />

    <Its:div runat="server" Type="SplitDown">
        <Its:div runat="server" Type="SplitTop" TopHeightPc="6.5">
            <Its:label runat="server" Text="■ 검사항목 리스트" Bold="true" Margin="3px 0px 0px 10px" />
            <Its:button runat="server" Label="복사(팝업)" ID="btn_COPY_POP" BackColor="CustomButton2" MarginTop="4" MarginLeft="50" Hidden="true" />
            <Its:button runat="server" Label="추가(팝업)" ID="btn_ADD_POP" BackColor="CustomButton2" MarginTop="4" Hidden="true" />
            <Its:button runat="server" Label="엑셀 양식" ID="btn_XLS_TEMPLATE" BackColor="CustomButton2" MarginTop="4" />
        <Its:button runat="server" Label="엑셀 올리기" ID="btn_XLS_UPLOAD" BackColor="CustomButton2" MarginTop="4" Hidden="true" />
        <input type="file" id="file_XLS" accept=".xlsx,.xls" style="display:none;" />
        <Its:button runat="server" Label="저장" ID="btn_SAVE_DETAIL" BackColor="CustomButton" MarginTop="4" Hidden="true" />
            <Its:button runat="server" Label="삭제" ID="btn_DEL_DETAIL" BackColor="CustomButton3" MarginTop="4" Hidden="true" />
        </Its:div>

        <Its:split runat="server" Type="Horizon" Resizeable="false" />

        <Its:div runat="server" Type="SplitDown">
            <Its:grid runat="server" ID="grid4" />
        </Its:div>
    </Its:div>
</asp:Content>

<%-- POP --%>
<asp:Content ContentPlaceHolderID="CPH_POP" runat="server">
    <%-- 검사항목 추가 팝업 --%>
    <Its:pop runat="server" ID="pop_ADDSTD" Type="common" Title="검사항목 추가" Width="1200" Height="400">
        <Its:div runat="server" Type="SplitTop" TopHeightPc="12" ID="Div2">
            <Its:combo runat="server" Label="검사구분" GPCD="STDTP" Field="STDTP" ID="cmb_STDTP_ADDSTD" ReadOnly="true" LabelWidth="70" InputWidth="100" />
            <Its:text runat="server" Label="품목코드" ID="txt_ITEMID_ADDSTD" ReadOnly="true" InputWidth="150" LabelWidth="70" />
            <Its:button runat="server" Label="추가" BackColor="CustomButton2" ID="btn_ADDSTD" MarginLeft="27" />
        </Its:div>

        <Its:split runat="server" Type="Horizon" Resizeable="false" />

        <Its:div runat="server" Type="SplitDown">
            <Its:grid runat="server" ID="grid_STD" />
        </Its:div>
    </Its:pop>

    <%-- 2026-12-03 리비전 도면 이미지 팝업 (리비전당 1장). 검사항목별 이미지 팝업은 뺐음 --%>
    <%--   한 줄: 검사구분·품목·리비전 + [도면 등록](파일 고르면 바로 등록, 있던 도면은 바뀜)·[도면 삭제]. 파일 선택 컨트롤은 숨김 --%>
    <Its:pop runat="server" ID="pop_DRAW" Type="common" Title="도면 이미지" Width="900" Height="620">
        <Its:div runat="server" Type="SplitTop" ID="Div3">
            <Its:text runat="server" Label="검사구분" ID="txt_STDTP_DRAW" ReadOnly="true" LabelWidth="60" InputWidth="80"  MarginTop="4" MarginBottom="4"/>
            <Its:text runat="server" Label="품목" ID="txt_ITEM_DRAW" ReadOnly="true" LabelWidth="40" InputWidth="320"  MarginTop="4" MarginBottom="4"/>
            <Its:text runat="server" Label="리비전" ID="txt_REVNUM_DRAW" ReadOnly="true" LabelWidth="50" InputWidth="40"  MarginTop="4" MarginBottom="4"/>
            <Its:button runat="server" Label="도면 삭제" BackColor="CustomButton3" ID="btn_DRAW_DEL" Float="right" MarginTop="4" MarginBottom="4" MarginRight="10" />
            <Its:button runat="server" Label="도면 등록" BackColor="CustomButton2" ID="btn_DRAW_SAVE" Float="right" MarginTop="4" MarginBottom="4" MarginRight="4" />
            <%-- StyleType simple 은 style 따옴표가 먼저 닫혀 Hidden 이 안 먹으므로 basic (어차피 숨김) --%>
            <Its:fileManager runat="server" StyleType="basic" FileType="image" ID="file_DRAW" Hidden="true" />
        </Its:div>

        <Its:split runat="server" Type="Horizon" Resizeable="false" />

        <Its:div runat="server" Type="SplitDown">
            <Its:img runat="server" ID="img_DRAW" Height="500" Width="860" />
        </Its:div>
    </Its:pop>

    <%-- 2026-12-17 검사기준 목록 관리 팝업 (TQC1001_CODE.js, R03 과 같음): 검사항목 그리드 목록 칸에서 "목록 관리…" 를 고르면 열림 --%>
    <Its:pop runat="server" ID="pop_CODE" Type="common" Title="검사기준 목록 관리" Width="560" Height="520">
        <Its:div runat="server" Type="SplitTop" ID="Div_CODE">
            <Its:text runat="server" Label="목록" ID="txt_CODE_GROUP" ReadOnly="true" LabelWidth="40" InputWidth="90" MarginTop="4" MarginBottom="4" />
            <Its:button runat="server" Label="삭제" BackColor="CustomButton3" ID="btn_CODE_DEL" Float="right" MarginTop="4" MarginBottom="4" MarginRight="10" />
            <Its:button runat="server" Label="저장" BackColor="CustomButton" ID="btn_CODE_SAVE" Float="right" MarginTop="4" MarginBottom="4" MarginRight="4" />
            <Its:button runat="server" Label="행추가" BackColor="CustomButton2" ID="btn_CODE_ADD" Float="right" MarginTop="4" MarginBottom="4" MarginRight="4" />
            <div id="lbl_CODE_HINT" style="clear:both; padding:2px 6px 4px; font-size:12px; color:#666;"></div>
        </Its:div>

        <Its:split runat="server" Type="Horizon" Resizeable="false" />

        <Its:div runat="server" Type="SplitDown">
            <Its:grid runat="server" ID="grid_CODE" />
        </Its:div>
    </Its:pop>

    <%-- 검사항목 복사 팝업 --%>
    <Its:pop runat="server" ID="pop_COPYSTD" Type="common" Title="검사항목 복사" Width="1600" Height="600">
        <Its:div runat="server" Type="SplitTop" TopHeightPc="5" ID="Div1">
            <Its:combo runat="server" Label="검사구분" GPCD="STDTP" Field="STDTP" ID="cmb_STDTP_COPYSTD" ReadOnly="true" LabelWidth="70" InputWidth="100" />
            <Its:button runat="server" Label="복사" BackColor="CustomButton2" ID="btn_COPYSTD" MarginLeft="27" />
        </Its:div>

        <Its:split runat="server" Type="Horizon" Resizeable="false" />

        <Its:div runat="server" Type="SplitDown">
            <Its:div runat="server" Type="SplitTop" TopHeightPc="40">
                <Its:grid runat="server" ID="grid2_COPY" />
            </Its:div>

            <Its:split runat="server" Type="Horizon" Resizeable="false" />

            <Its:div runat="server" Type="SplitDown">
                <Its:div runat="server" Type="SplitLeft" LeftWidthPc="20">
                    <Its:grid runat="server" ID="grid3_COPY" />
                </Its:div>

                <Its:split runat="server" Type="Vertical" Resizeable="false" />

                <Its:div runat="server" Type="SplitRight">
                    <Its:grid runat="server" ID="grid4_COPY" />
                </Its:div>
            </Its:div>
        </Its:div>
    </Its:pop>
</asp:Content>