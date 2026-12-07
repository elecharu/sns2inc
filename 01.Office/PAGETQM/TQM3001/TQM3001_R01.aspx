<%-- TQM3001_R01: 품질관리 ▶ 협력사 클레임등록 --%>

<%-- PAGE --%>
<%@ Page Title="" Language="C#" MasterPageFile="~/Common/Master/MasterBase.master" AutoEventWireup="true" CodeFile="TQM3001_R01.aspx.cs" Inherits="TQM3001_R01" %>

<%-- HEAD --%>
<asp:Content ContentPlaceHolderID="CPH_HEAD" runat="Server">
    <script type="text/javascript" src="TQM3001_R01.js?ver=<%= BasePage.srcVersion %>"></script>
</asp:Content>

<%-- SEARCH --%>
<asp:Content ContentPlaceHolderID="CPH_SEARCH" runat="Server">
    <Its:div runat="server" Type="SearchPanel" ID="sdiv1">
        <Its:month runat="server" Label="발생월" ID="mon_SMONTH" Field="SMONTH" />
        <Its:button runat="server" Label="클레임통보서 출력" ID="btn_PRINT_CLAIM" MarginLeft="20" BackColor="CustomButton2" />
        <%-- 체크한 협력사의 클레임 승인 / 승인취소. 승인자: 품질팀(44C10) --%>
        <Its:find runat="server" Label="승인자" ID="find_APRVEMP" Field="APRVEMP" REF01="44C10" GPCD="EMPCD" InputWidth="80" NameWidth="100" MarginLeft="20" />
        <Its:button runat="server" Label="승인" ID="btn_APPROVE" Width="80" BackColor="CustomButton" MarginLeft="10" />
        <Its:button runat="server" Label="승인취소" ID="btn_APPROVE_CANCEL" Width="80" BackColor="CustomButton3" MarginLeft="10" />
    </Its:div>
</asp:Content>

<%-- BODY --%>
<asp:Content ContentPlaceHolderID="CPH_BODY" runat="Server">
    <%-- 왼쪽: 발생월 협력사(귀책처) 목록 --%>
    <Its:div runat="server" Type="SplitLeft" LeftWidthPc="30">
        <Its:grid runat="server" ID="grid1" />
    </Its:div>

    <Its:split runat="server" Type="Vertical" />

    <%-- 오른쪽: 클레임 머리글 / 품목별 발생 손실 비용 --%>
    <Its:div runat="server" Type="SplitRight">
        <Its:div runat="server" Type="SplitTop" TopHeightPc="34" ID="hdiv1">
            <Its:label runat="server" Text="■ CLAIM 통보서" Bold="true" Margin="3px 0px 0px 10px" />
            <Its:newline runat="server" />
            <%-- 문서번호 = 클레임키 (처음 저장할 때 SSI-yy-mm-NNN 으로 매김, 고칠 수 없음) --%>
            <Its:text runat="server" Label="문서번호" ID="txt_CLAIMKEY" InputWidth="130" ReadOnly="true" />
            <%-- 예정일자 = 작성일 (공문서 작성일로도 찍힘) --%>
            <Its:date runat="server" Label="예정일자" ID="date_PLANDATE" Field="PLANDATE" LabelWidth="100"/>
            <Its:date runat="server" Label="확정일자" ID="date_CONFDATE" Field="CONFDATE" />
            <Its:find runat="server" Label="담당" ID="find_EMPCD" Field="EMPCD" GPCD="EMPCD" InputWidth="80" NameWidth="100" />
            <%-- 결재란 검토 (담당 = 작성, 승인 = 승인 버튼의 승인자) --%>
            <Its:find runat="server" Label="검토" ID="find_REVEMP" Field="REVEMP" GPCD="EMPCD" InputWidth="80" NameWidth="100" />
            <Its:newline runat="server" />
            <Its:text runat="server" Label="수신" ID="txt_RECVNM" Field="RECVNM" InputWidth="200" />
            <Its:text runat="server" Label="참조" ID="txt_REFNM" Field="REFNM" InputWidth="252" />
            <Its:newline runat="server" />
            <%-- 제목·비고 오른쪽 끝을 참조 칸 끝에 맞춘 폭 --%>
            <Its:text runat="server" Label="제목" ID="txt_TITLE" Field="TITLE" InputWidth="545" />
            <Its:newline runat="server" />
            <Its:text runat="server" Label="비고" ID="txt_REMARK" Field="REMARK" InputWidth="545" />
            <Its:newline runat="server" />
            <%-- 임율은 클레임마다 직접 입력 (제반비용 산출표의 간접직·선별수정·LINE 정지 단가가 된다) --%>
            <Its:num runat="server" Label="간접직 임율(원/hr)" ID="num_RATE_IND" Field="RATE_IND" Value="0" LabelWidth="120" InputWidth="80" />
            <Its:num runat="server" Label="선별수정 임율(원/hr)" ID="num_RATE_SORT" Field="RATE_SORT" Value="0" LabelWidth="130" InputWidth="80" />
            <Its:num runat="server" Label="LINE 부가가치액(원/hr)" ID="num_VALADD" Field="VALADD" Value="0" LabelWidth="140" InputWidth="80" />
            <Its:newline runat="server" />
            <%-- 금액 요약 (화면 계산값, 저장하면 프로시저가 다시 계산해 저장) --%>
            <Its:num runat="server" Label="불량금액" ID="num_BADTOT" Value="0" ReadOnly="true" LabelWidth="70" InputWidth="90" />
            <Its:num runat="server" Label="제반비용" ID="num_ETCTOT" Value="0" ReadOnly="true" LabelWidth="70" InputWidth="90" />
            <Its:num runat="server" Label="예정금액" ID="num_TOTAMT" Value="0" ReadOnly="true" LabelWidth="70" InputWidth="90" />
            <Its:num runat="server" Label="인정금액" ID="num_ACPTTOT" Value="0" ReadOnly="true" LabelWidth="70" InputWidth="90" />
            <Its:num runat="server" Label="확정금액" ID="num_CONFTOT" Value="0" ReadOnly="true" LabelWidth="70" InputWidth="90" />
        </Its:div>

        <Its:split runat="server" Type="Horizon" Resizeable="false" />

        <Its:div runat="server" Type="SplitDown">
            <Its:div runat="server" Type="SplitTop" TopHeightPc="58">
                <Its:div runat="server" Type="SplitTop">
                    <Its:label runat="server" Text="■ 발생 손실 비용 · 이의제기 (노란 줄: 등록 뒤 새로 생긴 불량 품목, 승인된 클레임은 이의제기 칸만 수정·저장)" Bold="true" Margin="3px 0px 0px 10px" />
                </Its:div>
                <Its:split runat="server" Type="Horizon" Resizeable="false" />
                <Its:div runat="server" Type="SplitDown">
                    <Its:grid runat="server" ID="grid2" />
                </Its:div>
            </Its:div>
            <Its:split runat="server" Type="Horizon" Resizeable="false" />
            <Its:div runat="server" Type="SplitDown">
                <Its:div runat="server" Type="SplitTop">
                    <Its:label runat="server" Text="■ 제반비용 산출 (시간/수량·인원/비율·단가 입력, 임율 항목의 단가는 위 임율로 자동)" Bold="true" Margin="3px 0px 0px 10px" />
                </Its:div>
                <Its:split runat="server" Type="Horizon" Resizeable="false" />
                <Its:div runat="server" Type="SplitDown">
                    <Its:grid runat="server" ID="grid3" />
                </Its:div>
            </Its:div>
        </Its:div>
    </Its:div>
</asp:Content>
