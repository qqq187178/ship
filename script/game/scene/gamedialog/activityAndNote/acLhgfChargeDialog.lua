-- 礼花工坊 购买礼包的界面
acLhgfChargeDialog=commonDialog:new()

function acLhgfChargeDialog:new(callFunc)
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self

    nc.callFunc = callFunc

    G_ap("public/acFtyx/acFtyx1")
    return nc
end

function acLhgfChargeDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    if self.bgLayer then
        self.bgLayer:setOpacity(0)
    end

    local botBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, touchNum=1})

    -- 礼包展示
    self:initContent()

end

function acLhgfChargeDialog:initContent()
    -- 点旁边关闭界面用的
    local function touchFunc()
        if self.callFunc then
            self.callFunc()
        end
        self:close()
    end
    local contentBg = G_addSp_noPlist(self.bgLayer, "public/acLhgf/ac_lhgf_priBg.png", ccp(G_SW/2, G_SH/2), {anchorCcp=ccp(0.5, 0.5), childNum=2, scale=1, touchNum=2, layerNum=self.layerNum, callFun=touchFunc})
    self.contentBg = contentBg

    local bgW, bgH = G_getW(contentBg), G_getH(contentBg)

    -- 标题
    local titleLb = G_addWrapLb(contentBg, ccp(497, bgH-293), getlocal("ac_lhgf_lbChargeTitle"), G_getLS(50,18), 280, {isBold=true, anchorCcp=ccp(0.5, 0.5), lbType="center", fColor = ccc3(255, 254, 216)})
    titleLb:setRotationX(15)

    local descX = bgW-20
    local addRate = acLhgfVoApi:getAcCfg("vip")[1].vup
    local descLb = G_addWrapLb(contentBg, ccp(descX, titleLb:getPositionY()-54), getlocal("ac_lhgf_lbChargeDesc1"), G_getLS(20,16), bgW - 40, {anchorCcp=ccp(1, 1), lbType="right", fColor = ccc3(255, 255, 255)})
    local descLb2 = G_addWrapLb(contentBg, ccp(descX, descLb:getPositionY()-G_getH(descLb)), getlocal("ac_lhgf_lbChargeDesc2", {addRate*100}), G_getLS(20,16), G_getW(descLb), {anchorCcp=ccp(1, 1), lbType="right", fColor = ccc3(255, 255, 255)})
    
    local iconW = 100
    local iconSpace = 24
    local iconSpace2 = 20

    -- 解锁奖励预览
    local subTitle1 = G_addLb(contentBg, ccp(bgW/2, bgH-424), getlocal("ac_lhgf_lbRewardTitle1"), G_getLS(22, 20), {anchorCcp=ccp(0.5, 0.5), childNum=3})

    local show1 = acLhgfVoApi:getAcCfg("show1")
    local rTb1 = FormatItem(show1, nil, true)
    local rNum1 = #rTb1
    local oneLineNum1 = math.min(5, rNum1)

    local beginX1 = (bgW - oneLineNum1*(iconW+iconSpace) + iconSpace)/2+iconW/2
    local beginY1 = bgH - 445 - ((260 - math.ceil(rNum1/oneLineNum1)*(iconW+iconSpace2) + iconSpace2)/2+iconW/2)

    for k, v in pairs(rTb1) do
        local iconX = (k-1)%oneLineNum1*(iconW+iconSpace)+beginX1
        local iconY = beginY1 - (math.ceil(k/oneLineNum1) - 1)*(iconW+iconSpace2)
        G_addItem(contentBg, self.layerNum, ccp(iconX, iconY), iconW, v, {isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=2,showFdj=true,touchNum=3})
    end
    -- 充值奖励
    local subTitle2 = G_addLb(contentBg, ccp(bgW/2, bgH-732), getlocal("ac_lhgf_lbRewardTitle2"), G_getLS(22, 20), {anchorCcp=ccp(0.5, 0.5), childNum=3, fColor=ccc3(255, 255, 228)})

    local vip2Cfg = acLhgfVoApi:getAcCfg("vip")[2]
    if vip2Cfg.choose == 1 then -- 自选奖励
        self:addChooseNode()
    else -- 固定奖励
        local rTb2 = FormatItem(vip2Cfg.r, nil, true)
        local rNum2 = #rTb2
        local oneLineNum2 = math.min(5, rNum2)

        local beginX2 = (bgW - oneLineNum2*(iconW+iconSpace) + iconSpace)/2+iconW/2
        local beginY2 = bgH - 825
    
        for k, v in pairs(rTb2) do
            local iconX = (k-1)%oneLineNum2*(iconW+iconSpace)+beginX2
            G_addItem(contentBg, self.layerNum, ccp(iconX, beginY2), iconW, v, {isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=2,showFdj=true,touchNum=3})
        end
    end
    self:updateUI()
end

function acLhgfChargeDialog:addChooseNode()
    if self.botNode and G_isNull(self.botNode) == false then
        self.botNode:removeFromParentAndCleanup(true)
        self.botNode = nil
    end
    local nodeW, nodeH = G_getW(self.contentBg), G_getH(self.contentBg)
    self.botNode = CCNode:create()
    self.botNode:setAnchorPoint(ccp(0.5, 0.5))
    self.botNode:setPosition(ccp(G_getW(self.contentBg)/2, G_getH(self.contentBg)/2))
    self.botNode:setContentSize(CCSizeMake(nodeW, nodeH))
    self.contentBg:addChild(self.botNode, 2)

    local map1, map2 = acLhgfVoApi:getChooseMap()

    -- 选择奖励回调
    local function selectCallback()

    end
    local function changeReward(a, b, tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 选奖励弹板
        require "luascript/script/game/scene/gamedialog/activityAndNote/acXzzzRewardSelectSD"
        local titleStr = getlocal("ac_concharge_lab2")
        local rTb, curSelectIndex = acLhgfVoApi:getChooseRange(tag)
        local td = acXzzzRewardSelectSD:new()
        local function confirmCallBack(rIdx)
            G_showTipsDialog(getlocal("ac_hhjj_lb4"))

            acLhgfVoApi:setChooseR(tag, rIdx)

            self:addChooseNode()
        end
        local okBtnStr =  getlocal("superEquipLimit_tab1_drawBtn")
        local params = {layerNum = self.layerNum+1, titleStr = titleStr, width = 540, height = 525, dataTb={okBtnStr = getlocal("heroMiniSter_lb13"),tipsText = getlocal("ac_jyzdy_tips3"),confirmFun=confirmCallBack, curIdx=nil, rTb=rTb, curIdx=map2["p"..tag]}}
        td:init(params)
    end
    local vip2Cfg = acLhgfVoApi:getAcCfg("vip")[2]
    local rTb2 = FormatItem(vip2Cfg.r, nil, true)

    local chooseNum = vip2Cfg.num

    local iconW = 100
    local iconSpace = 24
    local beginX = (G_SW - chooseNum*(iconW+iconSpace) + iconSpace)/2+iconW/2
    local beginY = G_getH(self.contentBg) - 825
    for i = 1, chooseNum, 1 do
        local iconX = (i-1)%chooseNum*(iconW+iconSpace)+beginX

        local chooseRIdx = map2["p"..i]
        if chooseRIdx and rTb2[chooseRIdx] then
            local itemIcon = G_addItem(self.botNode, self.layerNum, ccp(iconX, beginY), iconW, rTb2[chooseRIdx], {isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=2,showFdj=true,touchNum=3})
            local changeSp = G_addSp(self.botNode, ccp(iconX+iconW/2, beginY+iconW/2), "ac_ftyx_btn_change.png", {anchorCcp=ccp(1, 1), childNum=3, layerNum=self.layerNum, touchNum=5, callFun=changeReward, tag=i})
        else
            local iconBg = G_addSp(self.botNode, ccp(iconX, beginY), "iconBg_blue.png", {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum=self.layerNum, touchNum=3, callFun=changeReward, tag=i})
            G_addSp(iconBg, getCenterPoint(iconBg), "ac_ftyx_btn_add.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
        end
    end

end

-- 解锁||领奖按钮
function acLhgfChargeDialog:refreshBtnNode()
    if self.btnNode and G_isNull(self.btnNode) == false then
        self.btnNode:removeFromParentAndCleanup(true)
        self.btnNode = nil
    end
    local nodeW, nodeH = G_getW(self.contentBg), G_getH(self.contentBg)
    self.btnNode = CCNode:create()
    self.btnNode:setAnchorPoint(ccp(0.5, 0.5))
    self.btnNode:setPosition(ccp(G_getW(self.contentBg)/2, G_getH(self.contentBg)/2))
    self.btnNode:setContentSize(CCSizeMake(nodeW, nodeH))
    self.contentBg:addChild(self.btnNode, 2)

    local curPriIdx, rFlag = acLhgfVoApi:getMaxUnlockPri()
    local vipCfg = acLhgfVoApi:getAcCfg("vip")
    local vvp = acLhgfVoApi:getAcCfg("vvp")
    local btnY = G_is5x(nodeH - 975, nodeH - 890)

    local function btnTouch(tag, obj)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 2 and curPriIdx == 2 and rFlag == 0 then -- 领充值奖励
            local cids = {}
            local map1, map2 = acLhgfVoApi:getChooseMap()            
            local needChooseNum = vipCfg[2].num or 0
            for k, v in pairs(map2) do
                table.insert(cids, v)
            end
            if #cids < needChooseNum then
                G_showTipsDialog(getlocal("ac_zzjx_lb6"))
                do return end
            end
            local function getCallBack()
                if G_checkCanRrefreshAfterRequest(self) == true then
                    self:refreshBtnNode()
                end
            end
            acLhgfVoApi:getChargeReward(cids, getCallBack)
        elseif tag > curPriIdx then
            local priceCN = vipCfg[tag].rank1
            local priceDE = vipCfg[tag].rank2
            local chargeIdx = tag
            if tag == 2 and curPriIdx == 1 then
                priceCN = vvp[1]
                priceDE = vvp[2]
                chargeIdx = 3
            end
            local parStr=(zgmatchCfg.lhgf+priceCN-1).."_"..chargeIdx
            if G_curPlatName()=="0" then
                ------- 直购测试接口 --------
                local function callBack()
                    G_closeAllCommonDialog()
                end
                    socketHelper:jzpy_testPay(parStr,callBack)
                ----- 直购测试接口 --------
            else
                if G_isGermony() == true then
                    parStr=(zgmatchCfg.lhgf+priceDE-1).."_"..chargeIdx
                    G_goZeroPay(priceDE,parStr,self.layerNum+1)
                else
                    vipVoApi:gotoRecharge_forZeroPay(priceCN, parStr)
                end
                G_closeAllCommonDialog()
            end
        end
    end

    local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]

    for i = 1, #vipCfg, 1 do
        local btnX = i == 1 and nodeW/2 - 130 or nodeW/2 + 130
        local btnPic = i == 1 and "ac_lhgf_btn3.png" or "ac_lhgf_btn2.png"
        local tempCfg = vipCfg[i]

        local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
        local moneyNum = RMBTb[tempCfg.rank1].rmb
        if G_isZhCN() == false then
            moneyNum=G_getMoney_new(tempCfg.rank2)
        end
        local btnStr = getlocal("ac_dybjj_lb1",{moneyNum,mType})

        if i > curPriIdx then
            if i == 2 and curPriIdx == 1 then
                local moneyNum2 = RMBTb[vvp[1]].rmb
                if G_isZhCN() == false then
                    moneyNum2=G_getMoney_new(vvp[2])
                end
                btnStr = getlocal("ac_dybjj_lb1",{moneyNum2,mType})
            end
        else
            if i == 1 then
                btnStr = getlocal("command_finish_tip")
            elseif i == 2 then
                btnStr = rFlag == 1 and getlocal("activity_hadReward") or getlocal("daily_scene_get")
            end
        end

        local chargeBtn = G_addBtn(self.btnNode, self.layerNum, ccp(btnX, btnY), btnStr, btnPic, btnPic, btnTouch, {touchNum=4, anchorCcp=ccp(0.5, 0.5), tag=i, ftag=111})
        local btnLb = tolua.cast(chargeBtn:getChildByTag(111),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(ccc3(0, 0, 0))
            if i == 1 then
                btnLb:setPositionY(34)
            elseif i == 2 then
                if (curPriIdx >= i and rFlag and rFlag == 0) or (curPriIdx == 1) or (rFlag == 1) then
                    btnLb:setPositionY(34)
                else
                    btnLb:setPositionY(27)
                end
            end
        end
        if i == 1 then
            if curPriIdx >= 1 then
                chargeBtn:setEnabled(false)
            end
        else
            if rFlag and rFlag > 0 then
                chargeBtn:setEnabled(false)
            end
            if curPriIdx <= 0 then
                local m1 = RMBTb[vipCfg[1].rank1].rmb
                local m2 = RMBTb[vvp[1]].rmb
                if G_isZhCN() == false then
                    m1 = G_getMoney_new(vipCfg[1].rank2)
                    m2 = G_getMoney_new(vvp[2])
                end
                local oldPriceLb = G_addLb(chargeBtn, ccp(G_getW(chargeBtn)/2, 45), getlocal("ac_lhgf_lbRMB", {m1, m2, mType}), G_getLS(18, 16), {anchorCcp=ccp(0.5, 0.5), childNum=3, fColor=G_ColorRed})
                G_addSp(oldPriceLb, getCenterPoint(oldPriceLb), "redline.jpg", {anchorCcp=ccp(0.5,0.5), scaleX=G_getW(oldPriceLb)/4, scaleY=0.5})
            end
        end
    end
end

function acLhgfChargeDialog:updateUI()
    -- 刷新按钮状态
    self:refreshBtnNode()
end

function acLhgfChargeDialog:dispose()
    G_rp("public/acFtyx/acFtyx1")
    G_rj("public/acLhgf/ac_lhgf_priBg.png")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
