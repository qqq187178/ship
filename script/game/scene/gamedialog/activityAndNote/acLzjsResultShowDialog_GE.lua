-- 活动 2022年端午节活动 阶段结束通知弹板（德国版本）
acLzjsResultShowDialog_GE=commonDialog:new()

function acLzjsResultShowDialog_GE:new(lastStageNum)
    local nc={
    }

    setmetatable(nc,self)
    self.__index=self

    nc.lastStageNum = lastStageNum

    return nc
end

function acLzjsResultShowDialog_GE:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    if self.bgLayer then
        self.bgLayer:setOpacity(0)
    end

    self:initContent()
end

function acLzjsResultShowDialog_GE:initContent()
    -- 点旁边关闭界面用的
    local function touchFunc()
        if self.callFunc then
            self.callFunc()
        end
        self:close()
    end
    local botBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, touchNum=1, callFun=touchFunc})
    
    -- 背景
    local contentBkg = G_addSp_noPlist(self.bgLayer, "public/acLzjs/ac_lzjs_resultBkg_v2.png", ccp(G_SW/2, G_SH/2), {anchorCcp=ccp(0.5, 0.5), childNum=2, scale=1, touchNum=2})
    ------------- 特效 -------------
    -- 飞机
    -- G_addOneEff(contentBkg, ccp(200, G_getH(contentBkg)-200), 9, "ac_lzjs_planeEff_",{delay=0.1,isblend=false,anchorCcp=ccp(0, 0),childNum=1})
    -- 火光
    local fireEffSp = G_addOneEff(contentBkg, ccp(100, 170), 9, "ac_lzjs_fireEff_",{delay=0.1,isblend=false,anchorCcp=ccp(0, 0),childNum=1, scale=2.0})
    G_setBlendFunc(fireEffSp, GL_SRC_ALPHA, GL_ONE)
    -- 左侧海浪
    G_addOneEff(contentBkg, ccp(175, 45), 9, "ac_lzjs_LWaveEff_",{delay=0.1,isblend=false,anchorCcp=ccp(1, 0),childNum=1})
    -- 右侧海浪
    G_addOneEff(contentBkg, ccp(180, 45), 9, "ac_lzjs_RWaveEff_",{delay=0.1,isblend=false,anchorCcp=ccp(0, 0),childNum=1, scale=2.0})
    ------------- 特效 -------------
    local titleBg = G_addSp(contentBkg, ccp(G_getW(contentBkg)/2, 60), "ac_lzjs_txtBg2.png", {anchorCcp=ccp(0.5, 0), childNum=1})

    -- 标题
    local titleStr = getlocal("ac_lzjs_lb_stageOver"..self.lastStageNum)
    local titleLb = G_addWrapLb(titleBg, getCenterPoint(titleBg), titleStr, G_getLS(20, 18), 200, {anchorCcp=ccp(0.5, 0.5),lbType="center", childNum=3})
    
    -- 描述
    local txtBg = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH/2-195), "ac_lzjs_txtBg1.png", {anchorCcp=ccp(0.5, 0.5), childNum=3})

    local rankNum = acLzjsVoApi:getSelfAllianceRankNum(self.lastStageNum)
    if rankNum then
        local topDescLb = G_addWrapLb(self.bgLayer, ccp(375, txtBg:getPositionY()), getlocal("ac_lzjs_lb_rewardSendTitle"), G_getLS(20, 18), 225, {anchorCcp=ccp(1, 0.5),lbType="right", childNum=4})
        
        local numX = 430
        local numY = topDescLb:getPositionY()

        if(rankNum < 4)then
            G_addSp(self.bgLayer, ccp(numX, numY), "common_rank"..rankNum.."Icon.png", {anchorCcp=ccp(0.5, 0.5), childNum=4})
        else
            local tempPic = G_addSp(self.bgLayer, ccp(numX, numY), "common_rank4Icon.png", {anchorCcp=ccp(0.5,0.5), opacity=0, childNum=4})
            G_addLb(tempPic, getCenterPoint(tempPic), rankNum, 20, {anchorCcp=ccp(0.5,0.5)})
        end
    else -- 未上榜
        G_addLb(txtBg, getCenterPoint(txtBg), getlocal("ac_Hfdz_task_tab2_lb4"), 20, {anchorCcp=ccp(0.5,0.5), childNum=1})
    end

    -- 确定按钮
    local btnY = 40
    local function sureFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:close()
    end
    local btnSure = G_addBtn(contentBkg, self.layerNum, ccp(G_getW(contentBkg)/2, btnY), getlocal("confirm"), "ac_lzjs_btnConfirm.png", "ac_lzjs_btnConfirmDown.png", sureFunc, {anchorCcp=ccp(0.5, 1), childNum=1, touchNum = 3})

    -- 描述
    local descStr_bot = getlocal("ac_lzjs_lb_rewardSendDesc")
    local botDescLb = G_addWrapLb(contentBkg, ccp(G_getW(contentBkg)/2, btnY - 70), descStr_bot, G_getLS(20,18), G_SW-40, {anchorCcp=ccp(0.5, 1),lbType="center", childNum=3, fColor=ccc3(243, 209, 92)})
end

function acLzjsResultShowDialog_GE:dispose()
    G_rj("public/acLzjs/ac_lzjs_resultBkg.png")

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end