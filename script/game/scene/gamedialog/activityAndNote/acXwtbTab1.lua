acXwtbTab1=commonDialog:new()

function acXwtbTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acXwtbTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.openClick = false

    self:initTableView()
    return self.bgLayer
end

function acXwtbTab1:initTableView()
    local vo=acXwtbVoApi:getAcVo()
    
    local reward = FormatItem(vo.acCfg.pool, nil, true)
    self.displayReward1 = self:getShowReward(reward) -- 需要乱序展示的奖励

    local tvPosY = 30
    self.tvH = self.parent.contentPosY - 30
    if vo.appear == 2 then
        tvPosY = 0
        self.tvH = self.parent.contentPosY
    end

    local function callFun(cell,idx,cellH)
        if vo.appear ~= 2 then
            self:tvHandler(cell,idx,cellH)
        else
            self:tvHandlerV2(cell,idx,cellH)
        end
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end

    self.tv = G_addTv(self.bgLayer, ccp(0,tvPosY), nil, CCSizeMake(G_SW, self.tvH), callFun, callFun2, self.tvH, 1, {childNum = 2})

    -- 底下的一行描述
    local descStr1 = getlocal("ac_xwtb_lb11", {FormatItem(vo.acCfg.drawProp)[1].num})
    if vo.appear == 2 then
        descStr1 = getlocal("ac_xwtb"..vo.appear.."_lb11", {FormatItem(vo.acCfg.drawProp)[1].num})
    end
    G_addWrapLb(self.bgLayer, ccp(G_SW*0.5, 5), descStr1, G_getLS(20,16), G_SW - 20, {anchorCcp=ccp(0.5, 0), lbType="center", childNum=3})
end

function acXwtbTab1:tvHandlerV2(cell,idx,cellH)
    local vo=acXwtbVoApi:getAcVo()
    local hasChosen = acXwtbVoApi:checkHasChoosed() -- 选过奖励没
    local isSuperAward = acXwtbVoApi:isSuperAwardRound()

    local contentBkg = G_addSp_noPlist(cell, "public/acXwtb/ac_xwtb_content_Bkg2.jpg", ccp(G_SW/2, self.tvH), {anchorCcp=ccp(0.5,1), childNum = 1})
    self.contentBkg = contentBkg
    
    -- 一行描述
    local topDescBg = G_addScale9Sp(contentBkg, ccp(G_getW(contentBkg)/2, G_getH(contentBkg)), "ac_xwtb2_txtBg.png", CCRect(8, 15, 1, 1), CCSizeMake(G_getW(contentBkg) - 20, 30), {anchorCcp=ccp(0.5, 1), childNum=1} )
    local descString = getlocal("ac_xwtb_lb5", {vo.lv})
    if isSuperAward == true then
        descString = getlocal("ac_xwtb_lb23", {vo.lv})
    end
    local descLb = G_addWrapLb(topDescBg, getCenterPoint(topDescBg), descString, G_getLS(20,16), G_getW(contentBkg) - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center"})

    -- 大奖图标
    local function selectReward()
        self:showRewardDialog()
    end
    local rewardBgPic = "ac_xwtb2_itemBg1.png"
    if hasChosen == false then
        rewardBgPic = "ac_xwtb2_itemBg2.png"
    end
    local bigRewardBg = G_addSp(contentBkg, ccp(G_getW(contentBkg)*0.5, topDescBg:getPositionY() - G_getH(topDescBg) + 30), rewardBgPic, {anchorCcp=ccp(0.5, 1), callFun = selectReward, layerNum = self.layerNum, touchNum = 4})
    if acXwtbVoApi:checkHasChoosed() == true then -- 已经选择的大奖的图标
        self:setBigRewardPic(bigRewardBg, 80)
    end

    -- 开启探宝按钮
    local btnX = G_SW - 150
    local function openDrawFunc()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if hasChosen == false then -- 没选择大奖
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_xwtb_lb9"),30)
            do return end
        end
        self.openClick = true
        self:showStartEff()
        -- 终点动画藏起来
        for i = 1, #self.cardList do
            local effSp = tolua.cast(self.cardList[i]:getChildByTag(4),"CCSprite")
            if effSp then
                effSp:stopAllActions()
                effSp:removeFromParentAndCleanup(true)
                effSp = nil
            end
        end
    end
    local drawBtnStr = getlocal("ac_xwtb_lb6")
    local oneKeyDrawStr = getlocal("ac_xwtb_lb7")
    if vo.appear == 2 then
        drawBtnStr = getlocal("ac_xwtb"..vo.appear.."_lb6")
        oneKeyDrawStr = getlocal("ac_xwtb2_lb7")
    end
    local openDrawBtn, openDrawMenu = G_addBtn(contentBkg, self.layerNum, ccp(bigRewardBg:getPositionX(), bigRewardBg:getPositionY() - G_getH(bigRewardBg)), drawBtnStr, "newUI_btn3.png", "newUI_btn3.png", openDrawFunc, {anchorCcp=ccp(0.5, 1), touchNum = 5})
    self.openDrawBtn = openDrawMenu
    -- 已领取大奖的文字
    self.topLbBg = G_addScale9Sp(contentBkg, ccp(bigRewardBg:getPositionX(), bigRewardBg:getPositionY() - G_getH(bigRewardBg) - 18), "ac_xwtb_gotTxtBg.jpg", CCRect(15,15,1,1), CCSizeMake(170, 30), {anchorCcp=ccp(0.5, 1)} )
    self.topLb = G_addWrapLb(self.topLbBg, ccp(G_getW(self.topLbBg)/2, G_getH(self.topLbBg)/2), getlocal("activity_hadReward"), G_getLS(20,16), G_getW(self.topLbBg) - 15, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorGreenNew})
    -- 一键探宝按钮
    local function oneKeyDrawFunc()
        self:oneKeyDraw()
    end
    local oneKeyDrawBtn, oneKeyDrawMenu = G_addBtn(contentBkg, self.layerNum, ccp(btnX, bigRewardBg:getPositionY() - G_getH(bigRewardBg)), oneKeyDrawStr, "newUI_btn1.png", "newUI_btn1.png", oneKeyDrawFunc, {anchorCcp=ccp(0.5, 1)})
    self.oneKeyDrawBtn = oneKeyDrawMenu
    oneKeyDrawBtn:setEnabled(vo.n < 25)
    -- 奖励预览按钮
    local function rewardPreviewFunc()
        self:showRewardPreviewDialog()
    end
    local previewBtnY = G_getH(contentBkg) - 15
    if vo.appear == 2 then
        previewBtnY = G_getH(contentBkg) - 50
    end
    self.rewardPreviewBtn = G_addBtn(contentBkg, self.layerNum, ccp(G_getW(contentBkg) - 15, G_getH(contentBkg) - 15), "", "ac_xwtb_previewBtnIcon.png", "ac_xwtb_previewBtnIcon.png", rewardPreviewFunc, {anchorCcp=ccp(1, 1)})
    self:resetBtnPos(acXwtbVoApi:checkIsNewTurn())
    if self.openClick == true then
        self:resetBtnPos(false)
    end

    -- 更换奖励按钮
    local function change()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:showRewardDialog(true)
    end

    local changeRewardBtn = G_addBtn(contentBkg, self.layerNum, ccp(bigRewardBg:getPositionX() + G_getW(bigRewardBg)/2 - 40, bigRewardBg:getPositionY() - 40), "", "ac_xwtb2_btnChange.png", "ac_xwtb2_btnChange.png", change, {anchorCcp=ccp(0, 1), touchNum=5})
    if hasChosen == false or acXwtbVoApi:checkIsNewTurn() == true then -- 当前没选择大奖或者没抽奖
        changeRewardBtn:setEnabled(true)
        changeRewardBtn:setVisible(true)
    else
        changeRewardBtn:setEnabled(false)
        changeRewardBtn:setVisible(false)
    end

    self:initCell(cell, self.tvH - 240)
end

function acXwtbTab1:tvHandler(cell,idx,cellH)
    local vo=acXwtbVoApi:getAcVo()
    local hasChosen = acXwtbVoApi:checkHasChoosed() -- 选过奖励没

    local contentBkg = G_addSp_noPlist(cell, "public/acXwtb/ac_xwtb_content_Bkg.jpg", ccp(20, self.tvH), {anchorCcp=ccp(0,1), childNum = 1})
    self.contentBkg = contentBkg
    -- 一行描述
    local topDescBg = G_addSp(contentBkg, ccp(G_getW(contentBkg)/2, G_getH(contentBkg) - 20), "ac_xwtb_txtBg.png", {anchorCcp=ccp(0.5, 0.5)})
    local descLb = G_addWrapLb(contentBkg, ccp(G_getW(contentBkg)/2, G_getH(contentBkg) - 20), getlocal("ac_xwtb_lb5", {vo.lv}), G_getLS(20,16), G_getW(contentBkg) - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center"})

    -- 大奖图标
    local function selectReward()
        self:showRewardDialog()
    end
    local bigRewardBg = G_addSp(contentBkg, ccp(G_getW(contentBkg)*0.5, topDescBg:getPositionY() - G_getH(topDescBg)/2), "ac_xwtb_bannerIcon.png", {anchorCcp=ccp(0.5, 1), callFun = selectReward, layerNum = self.layerNum, touchNum = 4})
    bigRewardBg:setOpacity(0)
    if acXwtbVoApi:checkHasChoosed() == true then -- 已经选择的大奖的图标
        self:setBigRewardPic(bigRewardBg, 70)
    end

    -- 道具数量
    local propData = FormatItem(vo.acCfg.drawProp)[1]
            
    local itemNumStr = vo.p
    local itemNumLb = G_addLb(contentBkg, ccp(G_getW(contentBkg) - 15, bigRewardBg:getPositionY() - G_getH(bigRewardBg) + 15), "x"..itemNumStr, 20, {anchorCcp=ccp(1, 0.5), childNum=2})
    local itemIcon, iconScale = G_getItemIcon(propData, 45, false, self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
    itemIcon:setAnchorPoint(ccp(1, 0.5))
    itemIcon:setPosition(itemNumLb:getPositionX() - G_getW(itemNumLb) - 10, itemNumLb:getPositionY())
    contentBkg:addChild(itemIcon, 2)
    G_addScale9Sp(contentBkg, ccp(G_getW(contentBkg) - 5, itemNumLb:getPositionY()), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(itemNumLb) + G_getW(itemIcon) * iconScale + 20, 40), {anchorCcp=ccp(1, 0.5), childNum=1, opacity = 180} )


    -- 开启探宝按钮
    local btnX = G_SW - 150
    local function openDrawFunc()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if hasChosen == false then -- 没选择大奖
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_xwtb_lb9"),30)
            do return end
        end
        self.openClick = true
        self:showStartEff()
        -- 终点动画藏起来
        for i = 1, #self.cardList do
            local effSp = tolua.cast(self.cardList[i]:getChildByTag(4),"CCSprite")
            if effSp then
                effSp:stopAllActions()
                effSp:removeFromParentAndCleanup(true)
                effSp = nil
            end
        end
    end
    local drawBtnStr = getlocal("ac_xwtb_lb6")
    local oneKeyDrawStr = getlocal("ac_xwtb_lb7")
    if vo.appear == 2 then
        drawBtnStr = getlocal("ac_xwtb"..vo.appear.."_lb6")
        oneKeyDrawStr = getlocal("ac_xwtb"..vo.appear.."_lb7")
    end

    local openDrawBtn, openDrawMenu = G_addBtn(contentBkg, self.layerNum, ccp(bigRewardBg:getPositionX(), bigRewardBg:getPositionY() - G_getH(bigRewardBg) - 5), drawBtnStr, "ac_common_btn17.png", "ac_common_btn18.png", openDrawFunc, {anchorCcp=ccp(0.5, 1)})
    self.openDrawBtn = openDrawMenu
    -- 已领取大奖的文字
    self.topLbBg = G_addScale9Sp(contentBkg, ccp(bigRewardBg:getPositionX(), bigRewardBg:getPositionY() - G_getH(bigRewardBg) - 18), "ac_xwtb_gotTxtBg.jpg", CCRect(15,15,1,1), CCSizeMake(170, 30), {anchorCcp=ccp(0.5, 1)} )
    self.topLb = G_addWrapLb(self.topLbBg, ccp(G_getW(self.topLbBg)/2, G_getH(self.topLbBg)/2), getlocal("activity_hadReward"), G_getLS(20,16), G_getW(self.topLbBg) - 15, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=G_ColorGreenNew})
    -- 一键探宝按钮
    local function oneKeyDrawFunc()
        self:oneKeyDraw() 
    end
    local oneKeyDrawBtn, oneKeyDrawMenu = G_addBtn(contentBkg, self.layerNum, ccp(btnX, bigRewardBg:getPositionY() - G_getH(bigRewardBg)), oneKeyDrawStr, "ac_common_btn15.png", "ac_common_btn16.png", oneKeyDrawFunc, {anchorCcp=ccp(0.5, 1)})
    self.oneKeyDrawBtn = oneKeyDrawMenu
    oneKeyDrawBtn:setEnabled(vo.n < 25)
    -- 奖励预览按钮
    local function rewardPreviewFunc()
        self:showRewardPreviewDialog()
    end
    self.rewardPreviewBtn = G_addBtn(contentBkg, self.layerNum, ccp(G_getW(contentBkg) - 15, G_getH(contentBkg) - 15), "", "ac_xwtb_previewBtnIcon.png", "ac_xwtb_previewBtnIcon.png", rewardPreviewFunc, {anchorCcp=ccp(1, 1)})
    self:resetBtnPos(acXwtbVoApi:checkIsNewTurn())
    if self.openClick == true then
        self:resetBtnPos(false)
    end

    -- 更换奖励按钮
    local function change()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:showRewardDialog(true)
    end

    local changeRewardBtn = G_addBtn(contentBkg, self.layerNum, ccp(bigRewardBg:getPositionX() + G_getW(bigRewardBg)/2 + 10, bigRewardBg:getPositionY()), "", "ac_xwtb_btnChange.png", "ac_xwtb_btnChange_down.png", change, {anchorCcp=ccp(0, 1)})
    if hasChosen == false or acXwtbVoApi:checkIsNewTurn() == true then -- 当前没选择大奖或者没抽奖
        changeRewardBtn:setEnabled(true)
        changeRewardBtn:setVisible(true)
    else
        changeRewardBtn:setEnabled(false)
        changeRewardBtn:setVisible(false)
    end

    self:initCell(cell, self.tvH - 200)
end

-- 选择的大奖图标显示
function acXwtbTab1:setBigRewardPic(parent, iconW)
    local vo=acXwtbVoApi:getAcVo()
    local rewardCfg = vo.acCfg.chooseRewardList
    local isSuperAward = acXwtbVoApi:isSuperAwardRound()
    if isSuperAward == true then
        rewardCfg = vo.acCfg.chooseRewardList2
    end

    local choosedItemData = FormatItem(rewardCfg[vo.b].r)[1]
    local function itemClick()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            propInfoDialog:create(sceneGame,choosedItemData,self.layerNum+1,nil,nil,nil,nil,nil,nil,true)
        end
        return false
    end
    local itemIcon, iconScale = G_getItemIcon(choosedItemData, iconW, true, self.layerNum,itemClick)
    itemIcon:setAnchorPoint(ccp(0.5, 0.5))
    itemIcon:setPosition(ccp(G_getW(parent)*0.5, G_getH(parent)*0.5))
    parent:addChild(itemIcon, 1)
    itemIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    if choosedItemData.type=="p" then
        G_showPropDetail2(choosedItemData.key,itemIcon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum-1)*20-9)--宝箱
    end

    local numLabel = GetTTFLabel("x"..FormatNumber(choosedItemData.num), 20 / iconScale)
    numLabel:setAnchorPoint(ccp(1, 0))
    numLabel:setPosition(itemIcon:getContentSize().width - 10, 5)
    itemIcon:addChild(numLabel, 1)
end

-- 一键弹探宝的逻辑
function acXwtbTab1:oneKeyDraw()
    local vo=acXwtbVoApi:getAcVo()
    local hasChosen = acXwtbVoApi:checkHasChoosed() -- 选过奖励没
    if hasChosen == false then -- 没选择大奖
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_xwtb_lb9"),30)
        do return end
    end

    local leftLatticeNum = 25 - vo.n -- 剩下的格子数
    local itemNum = vo.p -- 当前道具数量
    if leftLatticeNum * FormatItem(vo.acCfg.drawProp)[1].num > itemNum then -- 道具不足
        local function sureFun()
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),getlocal("ac_xwtb_lb17",{leftLatticeNum * FormatItem(vo.acCfg.drawProp)[1].num - itemNum}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        do return end
    end

    local function confirm()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.xwtb then
                acXwtbVoApi:updateData(sData.data.xwtb)
                local award = FormatItem(sData.data.xwtb.reward, true)
                for k, v in pairs(award) do
                    if v.type == "h" and v.eType == "s" then
                        heroVoApi:addSoul(v.key, v.num)
                    else
                        G_addPlayerAward(v.type, v.key, v.id, tonumber(v.num), nil, true)
                    end
                end
                G_showRewardTip(award, true)
                self:updateUI()
                -- 大奖的打点
                local isSuperAward = acXwtbVoApi:isSuperAwardRound()
                if isSuperAward == true then
                    G_dadian2("ac_xwtb_bigReward_super_"..vo.b, 1)
                else
                    G_dadian2("ac_xwtb_bigReward_"..vo.b, 1)
                end
            end
        end
        socketHelper:xwtb_lottery(0, 1, requestCallBack)
    end
    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("ac_xwtb_lb18",{leftLatticeNum * FormatItem(vo.acCfg.drawProp)[1].num}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
end

-- 翻卡片
function acXwtbTab1:turnCardFunc(cardIndex)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.xwtb then
            acXwtbVoApi:updateData(sData.data.xwtb)

            local award = FormatItem(sData.data.xwtb.reward, true)
            for k, v in pairs(award) do
                if v.type == "h" and v.eType == "s" then
                    heroVoApi:addSoul(v.key, v.num)
                else
                    G_addPlayerAward(v.type, v.key, v.id, tonumber(v.num), nil, true)
                end
            end
            G_showRewardTip(award, true)
            
            self:updateUI()
            -- 翻牌动画
            local effSp = tolua.cast(self.cardList[cardIndex]:getChildByTag(3),"CCSprite")
            if effSp then
                effSp:stopAllActions()
                effSp:removeFromParentAndCleanup(true)
                effSp = nil
                self:showCardEffect(self.cardList[cardIndex])
            else
                self:showCardEffect(self.cardList[cardIndex])
            end

            local vo=acXwtbVoApi:getAcVo()
            -- 大奖的打点
            local isBigReward = self:checkIsBigReward(sData.data.xwtb.reward)
            if isBigReward then
                G_dadian2("ac_xwtb_bigReward_"..vo.b, 1)
            end
        end
    end
    socketHelper:xwtb_lottery(cardIndex, 0, requestCallBack)
end

function acXwtbTab1:toNextRound()
    local vo=acXwtbVoApi:getAcVo()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.xwtb then
            acXwtbVoApi:updateData(sData.data.xwtb)
            self.openClick = false
            local reward = FormatItem(vo.acCfg.pool, nil, true)
            self.displayReward1 = self:getShowReward(reward) -- 需要乱序展示的奖励

            self:updateUI()
            self:showRewardDialog()
        end
    end
    socketHelper:xwtb_action(2, 0, realSwitchSubTab)
end

function acXwtbTab1:resetBtnPos(flag) -- flag==true 显示开启探宝按钮，否则的话就显示奖励预览按钮和一键探宝按钮
    if flag == true then -- 开启探宝按钮（没翻过牌的时候）
        self.openDrawBtn:setPositionX(G_getW(self.contentBkg)/2)
        self.oneKeyDrawBtn:setPositionX(99999)
        self.rewardPreviewBtn:setVisible(false)
        self.rewardPreviewBtn:setEnabled(false)
        self.topLbBg:setVisible(false)
        self.topLb:setVisible(false)
    else -- 翻过牌的话 （奖励预览图标 和 一键探宝按钮）
        self.openDrawBtn:setPositionX(99999)
        self.oneKeyDrawBtn:setPosition(ccp(G_getW(self.contentBkg)/2, self.openDrawBtn:getPositionY()))
        self.rewardPreviewBtn:setVisible(true)
        self.rewardPreviewBtn:setEnabled(true)
        self.topLbBg:setVisible(false)
        self.topLb:setVisible(false)
        -- 大奖领取过
        if acXwtbVoApi:hasGotBigReward() == true then
            self.topLbBg:setVisible(true)
            self.topLb:setVisible(true)
            self.oneKeyDrawBtn:setPosition(ccp(G_getW(self.contentBkg) - 150, self.openDrawBtn:getPositionY() + 50))
        end
    end
end

-- 选择大奖的弹板
function acXwtbTab1:showRewardDialog(changeFlag)
    local function sureFun(tag)
        if tag == nil then
            do return end
        end
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.xwtb then
                acXwtbVoApi:updateData(sData.data.xwtb)
                self:updateUI()
            end
        end
        socketHelper:xwtb_action(1, tag, realSwitchSubTab)
    end
    if acXwtbVoApi:checkHasChoosed() == false or changeFlag == true then -- 当前没选择大奖
        local vo=acXwtbVoApi:getAcVo()
        if acXwtbVoApi:checkHasSuperRewardLayer() == false then
            acXwtbVoApi:showSelectRewardSD(self.layerNum+1, CCSizeMake(600, 690), sureFun)
        else
            acXwtbVoApi:showSelectRewardWithTabSD(self.layerNum+1, sureFun)
        end
    end
end

-- 奖励预览的弹板
function acXwtbTab1:showRewardPreviewDialog()
    local sd=acXwtbRewardPreviewDialog:new()
    sd:init(self.layerNum+1,CCSizeMake(600, 740))
end

-- 牌面
function acXwtbTab1:initCell(cell, cellH)
    local vo=acXwtbVoApi:getAcVo()
    local cardW,cardH,cardM=116, 105
    if vo.appear == 2 then
        cardH = 85
    end
    local hnum,lnum = 5, 5 -- 5x5
    local sx,sy=30-cardW*0.5, cellH-cardH*0.5
    self.cardList = {}
    self.posTb = {}
    
    local function getPosTb(i,j)
        return ccp(sx+j*(cardW), sy-(cardH)*(i-1))
    end
    for i=1,hnum do
        for j=1,lnum do
            self:getCard(cell, getPosTb(i,j), i, j)
        end
    end
end

function acXwtbTab1:getCard(bkg, pos, i, j)
    local vo=acXwtbVoApi:getAcVo()
    local itemNum = vo.p
    local cardIndex = (i - 1) * 5 + j
    local isSuperAwardTurn = acXwtbVoApi:isSuperAwardRound()

    local cardStatus, rewardIdx = acXwtbVoApi:getCardStatus(cardIndex)
    local function clkCard()
        self:clickCard(cardIndex)
    end

    local displayReward = FormatItem(vo.acCfg.pool, nil, true) -- 正确顺序的奖励
    local isNew = acXwtbVoApi:checkIsNewTurn()
    local cardPic -- 默认没翻过
    
    if vo.appear == 1 then
        cardPic="ac_xwtb_cardBg2.png" -- 没翻过的
    
        if cardStatus == 1 or (isNew and self.openClick == false) then -- 翻过的 || 新的一轮奖励展示
            cardPic="ac_xwtb_cardBg1.png"
        end
        -- 还有一种终点的牌型
        if (isNew and cardIndex == 1 and self.openClick == false) or (rewardIdx == 1) then -- 新一轮开始的时候或者是翻到终点牌的时候
            cardPic="ac_xwtb_cardBg3.png"
        end
    elseif vo.appear == 2 then
        if isSuperAwardTurn == false then
            cardPic="ac_xwtb2_cardBg21.png"
        else
            cardPic="ac_xwtb2_cardBg22.png"
        end

        -- 翻过的 || 新的一轮奖励展示
        if cardStatus == 1 or (isNew and self.openClick == false) then
            cardPic="ac_xwtb2_cardBg1.png"
        end

        -- 通往下一层的特殊奖励
        if (isNew and cardIndex == 1 and self.openClick == false) or (rewardIdx == 1) then -- 新一轮开始的时候或者是翻到终点牌的时候
            if isSuperAwardTurn == false then
                cardPic="ac_xwtb2_cardBg31.png"
            else
                cardPic="ac_xwtb2_cardBg32.png"
            end
        end

    end

    local cardSp = G_addSp(bkg, pos, cardPic, {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=clkCard, tag=1000 + cardIndex, childNum = 2})

    table.insert(self.cardList, cardSp)
    table.insert(self.posTb, pos)
    
    local rewardItem = nil
    if isNew == true and self.openClick == false then
        rewardItem = self.displayReward1[cardIndex]
    elseif rewardIdx > 0 then
        rewardItem = displayReward[rewardIdx]
    else
        cardSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    end
    if ((isNew == true and self.openClick == false) or cardStatus == 1) and rewardItem then

        -- 终点的
        if (cardStatus == 1 and rewardIdx == 1) or (cardStatus == 0 and isNew == true and cardIndex == 1 and self.openClick == false) then -- 开始的时候第一个位置的奖励是前往下一层
            -- 终点卡片动画
            local effSp = tolua.cast(self.cardList[cardIndex]:getChildByTag(4),"CCSprite")
            if effSp then
                effSp:stopAllActions()
                effSp:removeFromParentAndCleanup(true)
                effSp = nil
                self:nextLayerEff(self.cardList[cardIndex])
            else
                self:nextLayerEff(self.cardList[cardIndex])
            end
        else -- 普通牌
            -- 移除终点卡片动画
            local effSp = tolua.cast(self.cardList[cardIndex]:getChildByTag(4),"CCSprite")
            if effSp then
                effSp:stopAllActions()
                effSp:removeFromParentAndCleanup(true)
                effSp = nil
            end

            local iconSize = 50
            if vo.appear == 2 then
                iconSize = 65
            end
            local iconSp, iconScale = G_getItemIcon(rewardItem, iconSize, true, self.layerNum + 1)
            iconSp:setAnchorPoint(ccp(0.5, 0.5))
            iconSp:setPosition(cardSp:getContentSize().width / 2, cardSp:getContentSize().height / 2)
            iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
            iconSp:setTag(11)
            cardSp:addChild(iconSp)
            if rewardItem.type=="p" then
                G_showPropDetail2(rewardItem.key,iconSp,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum-1)*20-9)--宝箱
            end
            local numLabel = G_addLb(iconSp, ccp(G_getW(iconSp) - 5, 5), "x"..FormatNumber(rewardItem.num), 16/iconScale, {anchorCcp=ccp(1, 0), childNum=1})
        end

    end

end

function acXwtbTab1:clickCard(cardIndex)
    local vo=acXwtbVoApi:getAcVo()
    local itemNum = vo.p
    local cardStatus, rewardIdx = acXwtbVoApi:getCardStatus(cardIndex)

    if acXwtbVoApi:checkHasChoosed() == false then -- 没选择大奖
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_xwtb_lb9"),30)
        do return end
    end

    -- 新的一层没翻过牌并且没点过开启探宝按钮
    if self.openClick == false and acXwtbVoApi:checkIsNewTurn() == true then
        local tipStr = getlocal("ac_xwtb_lb16")
        if vo.appear == 2 then
            tipStr = getlocal("ac_xwtb2_lb16")
        end
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
        do return end
    end

    if cardStatus == 0 then -- 没翻过的牌（普通奖励和大奖）
        if itemNum < FormatItem(vo.acCfg.drawProp)[1].num then -- 道具不足
            local tipStr = getlocal("ac_xwtb_lb8")
            if vo.appear == 2 then
                tipStr = getlocal("ac_xwtb"..vo.appear.."_lb8")
            end
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
        else
            self:turnCardFunc(cardIndex)
        end
    elseif cardStatus == 1 and rewardIdx == 1 then -- 终点 （先前往下一层，再选择大奖）
        -- 所有大奖都选完了
        if acXwtbVoApi:checkAllGetLimit() == true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_xwtb_lb20"),30)
            do return end
        end

        local function confirm()
            self:toNextRound()
        end
        -- 确认弹板
        local str = getlocal("ac_xwtb_lb14")
        if vo.n == 25 then
            str = getlocal("ac_xwtb_lb19")
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1)
    end
end

-- 检查单抽时抽到的是不是大奖
function acXwtbTab1:checkIsBigReward(rewardData)
    local isBigReward = false
    local acVo = acXwtbVoApi:getAcVo()
    if acVo.b and rewardData then
        local rewardCfg = acVo.acCfg.chooseRewardList
        local isSuperAward = acXwtbVoApi:isSuperAwardRound()
        if isSuperAward == true then
            rewardCfg = acVo.acCfg.chooseRewardList2
        end
        local bigRewardCfg = rewardCfg[acVo.b].r
        local itemData = FormatItem(bigRewardCfg)[1]
        local sReward = FormatItem(rewardData)[1]
        if sReward and itemData and sReward.type == itemData.type and sReward.key == itemData.key and sReward.num == itemData.num then
            isBigReward = true
        end
    end
    return isBigReward
end

function acXwtbTab1:updateUI()
    local acVo = acXwtbVoApi:getAcVo()
    if acVo ~= nil then
        if self ~= nil and self.tv ~= nil then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end

        if self.parent and self.parent.itemNumLb then
            local itemNumStr = acVo.p
            self.parent.itemNumLb:setString("x"..itemNumStr)
        end
    end
end

-- 点开始探宝按钮的时候的一个动画
function acXwtbTab1:showStartEff()
    
    if self.maskSp == nil then
        self.maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
        self.maskSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
        self.maskSp:setAnchorPoint(ccp(0, 0))
        self.maskSp:setPosition(0, 0)
        self.maskSp:setTouchPriority(-(self.layerNum - 1) * 20 - 11)
        self.maskSp:setOpacity(0)
        self.bgLayer:addChild(self.maskSp, 3)
    else
        do return end
    end
    
    if self.cardList then
        local function lastOneFinish()
            self:resetBtnPos(false) -- 把开启探宝按钮藏起来，显示奖励预览和一键探宝按钮
            if self and self.bgLayer then
                self.maskSp:removeFromParentAndCleanup(true)
                self.maskSp = nil
            end
        end
        local callFunc = CCCallFunc:create(lastOneFinish)
        for k, v in pairs(self.cardList) do
            self:turnAction(v, false)
            local move1 = CCMoveTo:create(0.4, ccp(G_SW / 2, (self.tvH - 200)/2))
            local delay1 = CCDelayTime:create(0.3)
            local move2 = CCMoveTo:create(0.2, ccp(self.posTb[k].x, self.posTb[k].y))
            v:runAction(G_getActionSequence({move1, delay1, move2, (k == 25 and callFunc or nil)}))
        end
    end
end

function acXwtbTab1:getShowReward(rewardTb) -- 乱序奖励
    local tmpTb = {}
    table.insert(tmpTb, rewardTb[1])

    local tbCopy = G_clone(rewardTb)
    table.remove(tbCopy, 1) -- 移掉第一个元素
    
    local tmp, index
	for i=1, #tbCopy-1 do
		index = math.random(i, #tbCopy)
		if i ~= index then
			tmp = tbCopy[index]
			tbCopy[index] = tbCopy[i]
			tbCopy[i] = tmp
		end
	end

    for i = 1, #tbCopy do
        table.insert(tmpTb, tbCopy[i])
    end
    return tmpTb
end

-- 卡片翻转的动画 flag = true 翻到正面 flag = false 翻到问号那面
function acXwtbTab1:turnAction(cardSp, flag)
    if flag == true then
        cardSp:setTouchPriority(0)
    else
        cardSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    end
    local acVo = acXwtbVoApi:getAcVo()
    local iconSize = 50
    if acVo.appear == 2 then
        iconSize = 65
    end
    local isSuperAward = acXwtbVoApi:isSuperAwardRound()
    
    local function onFlipHandler()
        
        local tmpFlag = (flag == true) and 1 or 2 -- 1 正面 2 反面

        local cardPic = "ac_xwtb_cardBg"..tmpFlag..".png"
        if acVo.appear == 2 then
            if tmpFlag == 1 then
                cardPic = "ac_xwtb2_cardBg"..tmpFlag..".png"
            else
                if isSuperAward == true then
                    cardPic = "ac_xwtb2_cardBg"..tmpFlag.."2.png"
                else
                    cardPic = "ac_xwtb2_cardBg"..tmpFlag.."1.png"
                end
            end

        end
        
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(cardPic)
        cardSp:setDisplayFrame(frame)
        
        local iconSp = tolua.cast(cardSp:getChildByTag(11), "LuaCCSprite")
        if G_checkIsSameNumber(tmpFlag, 1) then -- 翻开，显示奖励
            cardSp:setTouchPriority(0)
            if iconSp == nil then
                local rewardItem = acXwtbVoApi:getCardAwardByIndex(cardSp:getTag() - 1000)
                if rewardItem then
                    local iconSp = G_getItemIcon(rewardItem, iconSize, true, self.layerNum + 1, nil, nil, nil, nil, nil, true, 50, 16)
                    iconSp:setAnchorPoint(ccp(0.5, 0.5))
                    iconSp:setPosition(cardSp:getContentSize().width / 2, cardSp:getContentSize().height - 50)
                    iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
                    cardSp:addChild(iconSp)
                    if rewardItem.type=="p" then
                        G_showPropDetail2(rewardItem.key,iconSp,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum-1)*20-9)--宝箱
                    end
                end
            end
        else
            cardSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
            if iconSp then
                iconSp:removeFromParentAndCleanup(true)
                iconSp = nil
            end
        end
        
        local acArr = CCArray:create()
        local acScale = CCScaleTo:create(0.3, 1, 1)
        acArr:addObject(acScale)
        local seq = CCSequence:create(acArr)
        cardSp:runAction(seq)
    end
    
    local callFunc = CCCallFunc:create(onFlipHandler)
    local delay = CCDelayTime:create(2)
    local acArr = CCArray:create()
    local acScale = CCScaleTo:create(0.3, 0, 1)
    acArr:addObject(acScale)
    acArr:addObject(callFunc)
    local seq = CCSequence:create(acArr)
    cardSp:runAction(seq)
end

-- 翻牌动画
function acXwtbTab1:showCardEffect(cardSp)
    local acVo = acXwtbVoApi:getAcVo()
    if acVo.appear == 1 then
        self:turnCardEff1(cardSp)
    elseif acVo.appear == 2 then
        self:turnCardEff2(cardSp)
    end
end

function acXwtbTab1:turnCardEff1(cardSp)
    local effSp=CCSprite:createWithSpriteFrameName("redpai_14.png")
    G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)

    local pzArr=CCArray:create()
    for kk=2,14 do
        local nameStr="redpai_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr:addObject(frame)
    end
    
    local animation=CCAnimation:createWithSpriteFrames(pzArr)
    animation:setDelayPerUnit(0.05)
    local animate=CCAnimate:create(animation)
    effSp:setAnchorPoint(ccp(0.5, 0.5))
    effSp:setPosition(ccp(G_getW(cardSp) * 0.5, G_getH(cardSp)* 0.5))
    cardSp:addChild(effSp,5)
    effSp:setTag(3)
    effSp:runAction(animate)
end

function acXwtbTab1:turnCardEff2(cardSp)
    local picName = "ac_xwtb2_turnCard_10.png"
    local frame,animation

    local animArr=CCArray:create()
    for kk=4, 10 do
        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_xwtb2_turnCard_"..kk..".png")
        if frame then
           animArr:addObject(frame)
        end
    end

    local sp = CCSprite:createWithSpriteFrameName(picName)
    sp:setAnchorPoint(ccp(0.5, 0.5))
    sp:setPosition(ccp(G_getW(cardSp) * 0.5, G_getH(cardSp)* 0.5))
    sp:setTag(3)
    cardSp:addChild(sp, 5)
    animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(0.1)

    local function callbackFun( ... )
        -- 
    end
    local animate=CCAnimate:create(animation)
    local compfunc = CCCallFunc:create(callbackFun)
    local sArr =CCArray:create()
    sArr:addObject(animate)
    sArr:addObject(compfunc)
    local seq = CCSequence:create(sArr)
    sp:runAction(seq)
end

-- 下一层卡片的效果
function acXwtbTab1:nextLayerEff(sp)
    local acVo = acXwtbVoApi:getAcVo()
    local pzArr=CCArray:create()
    local flickerSp
    local flickerPos = ccp(G_getW(sp) * 0.5, G_getH(sp)* 0.5)
    if acVo.appear == 1 then
        local pzFrameName="daiji17.png"
        flickerSp=CCSprite:createWithSpriteFrameName(pzFrameName)
        G_setBlendFunc(flickerSp, GL_SRC_ALPHA, GL_ONE)
        for kk=6,17 do
            local nameStr="daiji"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                pzArr:addObject(frame)
            end
        end
    elseif acVo.appear == 2 then
        flickerPos = ccp(G_getW(sp) * 0.5 + 2, G_getH(sp)* 0.5)
        local pzFrameName="ac_xwtb2_flicker_10.png"
        flickerSp=CCSprite:createWithSpriteFrameName(pzFrameName)
        G_setBlendFunc(flickerSp, GL_SRC_ALPHA, GL_ONE)
        for kk=1,10 do
            local nameStr="ac_xwtb2_flicker_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                pzArr:addObject(frame)
            end
        end
    end

    local animation=CCAnimation:createWithSpriteFrames(pzArr)
    animation:setDelayPerUnit(0.1)
    local animate=CCAnimate:create(animation)
    flickerSp:setAnchorPoint(ccp(0.5,0.5))
    flickerSp:setPosition(flickerPos)
    sp:addChild(flickerSp,1)
    flickerSp:setTag(4)
    local repeatForever=CCRepeatForever:create(animate)
    flickerSp:runAction(repeatForever)
end

function acXwtbTab1:dispose()
    self.openClick = nil
    self.topLbBg = nil
    self.topLb = nil
    self.posTb= nil
    self.layerNum = nil
    self.tvH = nil
    self.openDrawBtn = nil
    self.oneKeyDrawBtn = nil
    self.rewardPreviewBtn = nil
    self.displayReward1 = nil
    self.tv = nil
    self.contentBkg = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

