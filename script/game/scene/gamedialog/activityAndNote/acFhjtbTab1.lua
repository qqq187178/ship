-- 活动复活节探宝 页签1（探宝）
acFhjtbTab1=commonDialog:new()

function acFhjtbTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    nc.rCellList = {}

    G_ap("public/acXytz/acXytzImages")
    G_ap("public/acFhjtb/acFhjtbEff1")
    G_ap("public/acFhjtb/acFhjtbEff2")
    G_ap("public/acFhjtb/acFhjtbEff3")
    G_ap("public/acFhjtb/acFhjtbEff4")
    G_ap("public/acFhjtb/acFhjtbEff5")

    return nc
end

function acFhjtbTab1:dispose()
    G_rp("public/acXytz/acXytzImages")
    G_rp("public/acFhjtb/acFhjtbEff1")
    G_rp("public/acFhjtb/acFhjtbEff2")
    G_rp("public/acFhjtb/acFhjtbEff3")
    G_rp("public/acFhjtb/acFhjtbEff4")
    G_rp("public/acFhjtb/acFhjtbEff5")
    G_rj("public/acFhjtb/ac_fhjtb_contentBkg.jpg")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acFhjtbTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    local acVo = acFhjtbVoApi:getAcVo()

    -- 各个格子点的坐标
    self.posTb = {
        ccp(321, 372.5),
        ccp(254, 340.5),
        ccp(187, 372.5),
        ccp(120, 404.5),
        ccp(53, 436.5),
        ccp(53, 500.5),
        ccp(120, 532.5),
        ccp(187, 564.5),
        ccp(187, 630.5),
        ccp(120, 659.5),
        ccp(53, 691.5),
        ccp(53, 755.5),
        ccp(120, 787.5),
        ccp(120, 851.5),
        ccp(187, 883.5),
        ccp(254, 851.5),
        ccp(320, 818.5),
        ccp(387, 851.5),
        ccp(453, 883.5),
        ccp(521, 851.5),
        ccp(521, 787.5),
        ccp(587, 750.5),
        ccp(588, 691.5),
        ccp(520, 659.5),
        ccp(453, 630.5),
        ccp(453, 564.5),
        ccp(520, 532.5),
        ccp(588, 501.5),
        ccp(588, 436.5),
        ccp(520, 404.5),
        ccp(453, 372.5),
        ccp(387, 340.5),
    }
    -- 当亲兔子的位置
    self.stayPosIndex = acVo.stay or 1

    -- 选择如意骰子点数的板子
    self:initSelectContent()

    self:initTableView()
    return self.bgLayer
end

function acFhjtbTab1:initTableView()
    -- 背景
    local contentBgStr = "public/acFhjtb/ac_fhjtb_contentBkg.jpg"
    local vo = acFhjtbVoApi:getAcVo()
    if vo and vo.acCfg.version >= 2 then
        contentBgStr = "public/acFhjtb/ac_fhjtb_contentBkg_v"..vo.acCfg.version..".jpg"
    end
    local contentBg = G_addSp_noPlist(self.bgLayer, contentBgStr, ccp(G_SW/2, G_SH - 112), {anchorCcp=ccp(0.5, 1), childNum=1})

    -- 活动时间、i
    self:initInfo()
    -- 进度
    self:refreshScheduleInfo()

    -- 奖励预览的弹板
    local function previewFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        acFhjtbVoApi:showRewardPreviewSD(self.layerNum+1)
    end
    local btnY = G_SH - 880
    if vo and vo.version >= 4 then
        btnY = G_SH - 298
    end
    local previewBtn, previewMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(15, btnY), "", "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", previewFunc, {anchorCcp=ccp(0, 0.5), childNum=4})

    -- 跳过动画
    local jumpNodeY = G_SH - 880
    local nodeW = 0
    local jumpNode = CCNode:create()
    jumpNode:setAnchorPoint(ccp(0.5, 0.5))

    -- 跳过按钮
    local jumpBg = G_addSp(jumpNode, ccp(0, 0), "ac_fhjtb_unselect.png", {anchorCcp=ccp(0,0.5), childNum=2})
    local flagStr = acFhjtbVoApi:getJumpEffFlag(flagValue)
    if flagStr == "1" then
        self.seleceFlag = "1"
    else
        self.seleceFlag = "0"
    end
    local function selectFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local curStatus = self.seleceFlag == "0" and "1" or "0"
        if self.jumpSp and tolua.cast(self.jumpSp, "LuaCCSprite") then
            self.jumpSp:setVisible(curStatus == "1")
        end
        self.seleceFlag = curStatus
        acFhjtbVoApi:setJumpEffFlag(curStatus)
    end
    self.jumpSp = G_addSp(jumpBg, getCenterPoint(jumpBg), "ac_fhjtb_selected.png", {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=2, layerNum=self.layerNum, callFun=selectFunc})
    self.jumpSp:setVisible(self.seleceFlag == "1")
    nodeW = nodeW + G_getW(jumpBg) + 10
    -- 文字
    local descLb = G_addLb(jumpNode, ccp(nodeW, 0), getlocal("ac_fhjtb_lb_jumpEff"), G_getLS(24, 20), {anchorCcp=ccp(0,0.5), fColor=ccc3(204, 204, 204), childNum=1})
    nodeW = nodeW + G_getW(descLb)
    local descTxtBg = G_addSp(descLb, getCenterPoint(descLb), "ac_fhjtb_jumpDescBg.png", {anchorCcp=ccp(0.5,0.5), childNum=-1, touchNum=2})

    jumpNode:setContentSize(CCSizeMake(nodeW,1))
    jumpNode:setPosition(ccp(G_SW/2, jumpNodeY))
    self.bgLayer:addChild(jumpNode, 4)

    -- 按钮
    self:initBtns()
    -- 奖励格子分布
    self:initCellMap()

    -- 成就按钮
    self:addAchiBtn()

    -- 骰子
    self.diceY = G_SH - 650
    local dicePic = "ac_xytz_dice5.png"
    self.diceSp=CCSprite:createWithSpriteFrameName(dicePic)
    self.diceSp:setAnchorPoint(ccp(0.5,0.5))
    self.diceSp:setPosition(ccp(G_SW/2, self.diceY))
    self.diceSp:setScale(0.5)
    self.bgLayer:addChild(self.diceSp,4)

    -- 当前身上带着的buff
    self:refreshBuffNode()
end

function acFhjtbTab1:addAchiBtn()
    local vo = acFhjtbVoApi:getAcVo()
    if vo and vo.version >= 4 then
        local function showAchiTaskSD()
            local function refreshFunc()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                self:updateUI()
                
                if self.achiRP then
                    local hasR = acFhjtbVoApi:checkHasAchiR()
                    self.achiRP:setVisible(hasR)
                end
            end
            acFhjtbVoApi:showAchiTaskSD(self.layerNum+1, refreshFunc)
        end
        local str = "ac_fhjtb_achiEff_"
        local btnStr = "ac_fhjtb_btnAchi.png"
        local vo = acFhjtbVoApi:getAcVo()
        if vo.acCfg.version == 5 then       --目前只有版本5换了这个特效
            str = "ac_fhjtb_achiEff_v5_"
            btnStr = "ac_fhjtb_btnAchi_v5.png"
        end
        local btnPos = G_is5x(ccp(93, 230), ccp(50, 120))
        local btnAchi = G_addBtn(self.bgLayer, self.layerNum, btnPos, "", btnStr, btnStr, showAchiTaskSD, {anchorCcp=ccp(0.5, 0.5), childNum=4})
        self.achiRP = G_addOneEff(btnAchi, getCenterPoint(btnAchi), 9, str,{startIdx=0,scale = 1,delay=0.1, blendInfo={GL_SRC_ALPHA, GL_ONE}})
        -- G_addSp(btnAchi, ccp(G_getW(btnAchi)-10, G_getH(btnAchi)-10), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
        local hasR = acFhjtbVoApi:checkHasAchiR() -- 是否有成就奖励
        -- self.achiRP:setVisible(hasR)
        local btnLbBg = G_addSp(btnAchi, ccp(G_getW(btnAchi)/2, 10), "ac_fhjtb_jumpDescBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
        G_addLb(btnLbBg, getCenterPoint(btnLbBg), getlocal("achievement_name"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5)})
    end
end

function acFhjtbTab1:refreshBuffNode()
    if self.buffNode and tolua.cast(self.buffNode, "CCNode") then
        self.buffNode:removeFromParentAndCleanup(true)
        self.buffNode = nil
    end
    -- 测试
    -- local buffList = {
    --     b1=1,
    --     b3=4,
    --     b4=2
    -- }
    local buffList = acFhjtbVoApi:getCurBuff()
    self.buffNode = CCNode:create()
    self.buffNode:setAnchorPoint(ccp(0.5, 0.5))
    
    if SizeOfTable(buffList) > 0 then
        local beginY = 0
        for k, v in pairs(buffList) do
            local showInfo = {fhj={}}
            showInfo.fhj[k]=v
            local showData = FormatItem(showInfo)[1]
            local itemIcon, iconScale = G_getItemIcon(showData,60,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1,true)
            if itemIcon then
                itemIcon:setAnchorPoint(ccp(0.5, 0.5))
                itemIcon:setPosition(ccp(0, beginY))
                itemIcon:setTouchPriority(-(self.layerNum-1)*20-2)
                self.buffNode :addChild(itemIcon, 1)

                local numLb = G_addLb(itemIcon, ccp(G_getW(itemIcon) + 15, 10), "x"..v, 18/iconScale, {anchorCcp=ccp(1, 0), childNum=2})
            end

            beginY = beginY - 40
        end
    end

    self.buffNode:setContentSize(CCSizeMake(50,1))
    self.buffNode:setPosition(ccp(self.diceSp:getPositionX() - 70, self.diceSp:getPositionY() + 10))
    self.bgLayer:addChild(self.buffNode, 4)
end

function acFhjtbTab1:initInfo()
    -- 活动时间
	local timebg=G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH - 160), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW - 40, 60), {anchorCcp=ccp(0.5,1), childNum=2, opacity=0} )
    local infoKey = "ac_fhjtb_tab1_info"
    local infoCount = 6
    local paramTb = {}
    local fontSize = G_getLS(20, 18)
    local timeLb1 = G_addWrapLb(timebg, ccp(G_getW(timebg)/2, G_getH(timebg) - 5), getlocal("activity_timeLabel"), fontSize, G_getW(timebg) - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})
    local timeLb2 = G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, timeLb1:getPositionY() - G_getH(timeLb1) - 5), acFhjtbVoApi:getTimeStr(), fontSize, G_getW(timebg) - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})

    -- i
    G_addInfoBtn(timebg, self.layerNum, ccp(G_getW(timebg) - 25, timeLb2:getPositionY() + 3), infoCount, infoKey, {childNum=5, anchorCcp=ccp(1, 0.5), paramTb=paramTb})
end

function acFhjtbTab1:initBtns()
    if self.btnBg and tolua.cast(self.btnBg, "LuaCCScale9Sprite") then
        self.btnBg:removeFromParentAndCleanup(true)
        self.btnBg = nil
    end
    local btnBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9,9,2,2), CCSizeMake(G_SW, 120), {anchorCcp=ccp(0, 0), childNum=4, opacity=0})
    self.btnBg = btnBg

    local btnY = 35
    local diceCfg = acFhjtbVoApi:getAcCfg("acProp1")
    local diceInfo = FormatItem(diceCfg, nil, true)
    local dice1 = diceInfo[1]
    local ownNum1 = acFhjtbVoApi:getAcItemNum(dice1.type, dice1.key)
    local dice2 = diceInfo[2]
    local ownNum2 = acFhjtbVoApi:getAcItemNum(dice2.type, dice2.key)
    -- 普通骰子
    local function throwHandler(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 道具数量不足
        if ownNum1 <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_gpsj_lb8",{dice1.name}),28)
            do return end
        end

        self:throwDiceFunc(tag)
    end

    -- 如意骰子
    local function throwHandler1(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 道具数量不足
        if ownNum2 <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_gpsj_lb8",{dice2.name}),28)
            do return end
        end

        self:showSelectContent()
    end

    -- 普通投掷
    local btnThrow1 = G_addBtn(btnBg, self.layerNum, ccp(G_getW(btnBg)/2 - 145, btnY), getlocal("ac_fhjtb_lb_throw1"), "newUI_btn5.png", "newUI_btn5.png", throwHandler, {anchorCcp=ccp(0.5, 0.5), tag=1})
    self.btnThrow1 = btnThrow1
    -- 精准投掷
    local btnThrow2 = G_addBtn(btnBg, self.layerNum, ccp(G_getW(btnBg)/2 + 145, btnY), getlocal("ac_fhjtb_lb_throw2"), "newUI_btn4.png", "newUI_btn4.png", throwHandler1, {anchorCcp=ccp(0.5, 0.5), tag=2})
    self.btnThrow2 = btnThrow2

    local costNodeY = 75
    local itemIconSize = 40

    -- 普通骰子数量展示
        
    -- 前往获取
    local function getWayShow(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local wayTb = acFhjtbVoApi:getAcCfg("getAcP1")
        if tag == 200 then
            wayTb = acFhjtbVoApi:getAcCfg("getAcP2")
        end
        acFhjtbVoApi:showPropGetWaysSD(self.layerNum + 1, getlocal("tactical_getWay"), "fhjtb", wayTb)
    end
    local nodeW1 = 0
    local diceNode1 = CCNode:create()
    diceNode1:setAnchorPoint(ccp(0.5, 0.5))

    local diceSp1 = G_getItemIcon(dice1,itemIconSize,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
    if diceSp1 then
        diceSp1:setAnchorPoint(ccp(0, 0.5))
        diceSp1:setPosition(nodeW1, 0)
        diceSp1:setTouchPriority(-(self.layerNum-1)*20-2)
        diceNode1:addChild(diceSp1)
        nodeW1 = nodeW1 + itemIconSize
    end
    local costLb1 = G_addLb(diceNode1, ccp(nodeW1, 0), getlocal("ac_redbagback_lb3", {ownNum1, dice1.num}), 20, {anchorCcp=ccp(0,0.5)})
    costLb1:setColor(ownNum1 > 0 and G_ColorWhite or G_ColorRed)
    nodeW1 = nodeW1 + G_getW(costLb1)
    local getBtn1 = G_addBtn(diceNode1, self.layerNum, ccp(nodeW1, 0), "", "newUI_plusBtn.png", "newUI_plusBtn.png", getWayShow, {anchorCcp=ccp(0, 0.5), tag=100})
    nodeW1 = nodeW1 + G_getW(getBtn1) + 5
    diceNode1:setContentSize(CCSizeMake(nodeW1,1))
    diceNode1:setPosition(ccp(G_getW(btnThrow1)/2, costNodeY))
    btnThrow1:addChild(diceNode1)
    btnThrow1:setEnabled(ownNum1 > 0)

    -- 如意骰子数量展示
    local nodeW2 = 0
    local diceNode2 = CCNode:create()
    diceNode2:setAnchorPoint(ccp(0.5, 0.5))
    local diceSp2 = G_getItemIcon(dice2,itemIconSize,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
    if diceSp2 then
        diceSp2:setAnchorPoint(ccp(0, 0.5))
        diceSp2:setPosition(nodeW2, 0)
        diceSp2:setTouchPriority(-(self.layerNum-1)*20-2)
        diceNode2:addChild(diceSp2)
        nodeW2 = nodeW2 + itemIconSize
    end
    local costLb2 = G_addLb(diceNode2, ccp(nodeW2, 0), getlocal("ac_redbagback_lb3", {ownNum2, dice2.num}), 20, {anchorCcp=ccp(0,0.5)})
    costLb2:setColor(ownNum2 > 0 and G_ColorWhite or G_ColorRed)
    nodeW2 = nodeW2 + G_getW(costLb2)
    local getBtn2 = G_addBtn(diceNode2, self.layerNum, ccp(nodeW2, 0), "", "newUI_plusBtn.png", "newUI_plusBtn.png", getWayShow, {anchorCcp=ccp(0, 0.5), tag=200})
    nodeW2 = nodeW2 + G_getW(getBtn2) + 5
    diceNode2:setContentSize(CCSizeMake(nodeW2,1))
    diceNode2:setPosition(ccp(G_getW(btnThrow2)/2, costNodeY))
    btnThrow2:addChild(diceNode2)
    btnThrow2:setEnabled(ownNum2 > 0)

end

function acFhjtbTab1:initCellMap()
    if self.latticeMap and tolua.cast(self.latticeMap, "LuaCCScale9Sprite") then
        self.latticeMap:removeFromParentAndCleanup(true)
        self.latticeMap = nil
    end
    local latticeMap = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH - 25), "BlackAlphaBg.png", CCRect(9,9,2,2), CCSizeMake(640, 1136), {anchorCcp=ccp(0.5, 1), childNum=2, opacity=0})
    self.latticeMap = latticeMap

    -- 奖励格子
    local cellListCfg = acFhjtbVoApi:getAcCfg("cellList")
    for k, v in pairs(cellListCfg) do
        self:addRewardCell(k, v, self.posTb[k], latticeMap)
    end

    -- 兔子
    local curPos = self.posTb[self.stayPosIndex]
    local rabbitStr = "ac_fhjtb_rabbit.png"
    local vo = acFhjtbVoApi:getAcVo()
    if vo and vo.acCfg.version >= 2 then
        rabbitStr = "ac_fhjtb_rabbit_v"..vo.acCfg.version..".png"
    end
    self.rabbitSp = G_addSp(self.latticeMap, ccp(curPos.x, curPos.y + 25), rabbitStr, {anchorCcp=ccp(0.5, 0.5), childNum=10})

    -- 光圈
    -- self.selectSp = G_addSp(self.latticeMap, ccp(curPos.x, curPos.y), "ac_fhjtb_curStep.png", {anchorCcp=ccp(0.5, 0.5), childNum=9})
end

function acFhjtbTab1:addRewardCell(cellId, cellCfg, pos, parent)
    local cellData=acFhjtbVoApi:getCellList(cellId)
    local cellBgStr
    local vo = acFhjtbVoApi:getAcVo()
    if cellId == 1 then -- 起点
        cellBgStr = "ac_fhjtb_lattice3.png"
        if vo and vo.acCfg.version >= 2 then
            cellBgStr = "ac_fhjtb_lattice3_v"..vo.acCfg.version..".png"
        end
    elseif cellId%2 == 0 then
        cellBgStr = "ac_fhjtb_lattice1.png"
        if vo and vo.acCfg.version >= 2 then
            cellBgStr = "ac_fhjtb_lattice1_v"..vo.acCfg.version..".png"
        end
    else
        cellBgStr = "ac_fhjtb_lattice2.png"
        if vo and vo.acCfg.version >= 2 then
            cellBgStr = "ac_fhjtb_lattice2_v"..vo.acCfg.version..".png"
        end
    end

    --调整左侧遮挡
    local cdNum = 1
    if cellId == 5 or cellId == 8 or cellId == 11 or cellId == 13 then
        cdNum = 2
    end

    local cellSp = G_addSp(parent, pos, cellBgStr, {anchorCcp=ccp(0.5,0.5), childNum=cdNum})

    if cellCfg.cType == 2 or cellCfg.cType == 3 or cellCfg.cType == 6 then -- 奖励格子
        local colorTb = {
            ccc3(255, 255, 255),
            ccc3(25, 255, 214),
            ccc3(101, 227, 254),
            ccc3(177, 105, 243),
            ccc3(243, 209, 92)
        }
        local cellLv = cellData and cellData or 1
        local colorIndex = math.min(SizeOfTable(colorTb), cellLv)
        -- 等级
        if cellCfg.cType ~= 6 then -- 6类型的奖励不能升级
            G_addSp(cellSp,ccp(G_getW(cellSp)/2, G_getH(cellSp)),"ac_fhjtb_djdi.png",{anchorCcp=ccp(0.5, 1)})
            local lvLb = G_addLb(cellSp, ccp(G_getW(cellSp)/2, G_getH(cellSp)), G_LV()..cellLv, 14, {anchorCcp=ccp(0.5, 1), fColor=colorTb[colorIndex]})
            lvLb:setTag(1000)
        else
        end

        -- 道具图标
        local rInfo = FormatItem(cellCfg.r)[1]
        local canGetNum = rInfo.num
        if cellLv > 0 and cellCfg.nums then
            canGetNum = cellCfg.nums[cellLv]
        end
        -- rInfo.num = canGetNum
        -- local rIconSize = 55
        -- local rSp = G_getItemIcon(rInfo,rIconSize,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
        -- if rSp then
        --     rSp:setAnchorPoint(ccp(0.5, 0.5))
        --     rSp:setPosition(getCenterPoint(cellSp))
        --     rSp:setTouchPriority(-(self.layerNum-1)*20-2)
        --     rSp:setTag(1001)
        --     cellSp:addChild(rSp)
        -- end
        -- if rSp and rInfo.type == "p" then
        --     G_showPropDetail2(rInfo.key,rSp,nil,nil,self.layerNum+1,88,0, -326, nil, -(self.layerNum - 1) * 20 - 3)
        -- end

        self:addItemIcon(cellSp, cellLv, cellCfg)

        -- 道具数量
        local numBg = G_addSp(cellSp, ccp(G_getW(cellSp)/2, 10), "ac_fhjtb_numBg.png", {anchorCcp=ccp(0.5, 0), childNum=1})
        local numLb = G_addLb(cellSp, ccp(numBg:getPositionX(), numBg:getPositionY()+G_getH(numBg)/2), "x"..FormatNumber(canGetNum), 18, {anchorCcp=ccp(0.5, 0.5), childNum=2})
        numLb:setTag(3000)
    elseif cellCfg.cType == 4 then -- 固定buff（前进点数值的buff或者debuff）
        local bid = cellCfg.bid
        local showInfo = {fhj={}}
        showInfo.fhj[bid]=1
        local showData = FormatItem(showInfo)[1]
        local iconSize = 60
        local itemIcon = G_getItemIcon(showData,iconSize,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1,true)
        if itemIcon then
            itemIcon:setAnchorPoint(ccp(0.5, 0.5))
            itemIcon:setPosition(ccp(G_getW(cellSp)/2, G_getH(cellSp)/2 + 5))
            itemIcon:setTouchPriority(-(self.layerNum-1)*20-2)
            itemIcon:setTag(1001)
            cellSp:addChild(itemIcon)
        end
    elseif cellCfg.cType == 5 then -- 随机buff
        local showInfo = {fhj={}}
        showInfo.fhj["b999"]=1
        local showData = FormatItem(showInfo)[1]
        local iconSize = 60
        local itemIcon = G_getItemIcon(showData,iconSize,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1,true)
        if itemIcon then
            itemIcon:setAnchorPoint(ccp(0.5, 0.5))
            itemIcon:setPosition(ccp(G_getW(cellSp)/2, G_getH(cellSp)/2 + 5))
            itemIcon:setTouchPriority(-(self.layerNum-1)*20-2)
            itemIcon:setTag(1001)
            cellSp:addChild(itemIcon)
        end
    end

    self.rCellList[cellId] ={sp=cellSp, cellCfg=cellCfg}
end

function acFhjtbTab1:refreshRCell(cellId)
    -- 更新格子点的等级、奖励等信息
    local cellInfo = self.rCellList[cellId]
    -- 等级
    if cellInfo then
        local cellLv = acFhjtbVoApi:getCellList(cellId)
        local curLv = cellLv and cellLv or 1
        local cellSp = cellInfo.sp
        local cellCfg = cellInfo.cellCfg
        if cellSp then
            local lvLb = cellSp:getChildByTag(1000)
            if lvLb and tolua.cast(lvLb, "CCLabelTTF") then
                lvLb:setString(G_LV()..curLv)
                local colorTb = {
                    ccc3(255, 255, 255),
                    ccc3(25, 255, 214),
                    ccc3(101, 227, 254),
                    ccc3(177, 105, 243),
                    ccc3(243, 209, 92)
                }
                local colorIndex = math.min(SizeOfTable(colorTb), cellLv)
                lvLb:setColor(colorTb[colorIndex])
            end

            local numLb = cellSp:getChildByTag(3000)
            if numLb and tolua.cast(numLb, "CCLabelTTF") then
                if curLv > 0 and cellCfg.nums then
                    local canGetNum = cellCfg.nums[curLv]
                    numLb:setString("x"..FormatNumber(canGetNum))

                    self:addItemIcon(cellSp, curLv, cellCfg)
                end
            end
        end
    end
end

function acFhjtbTab1:addItemIcon(parent, cellLv, cellCfg)
    local rInfo = FormatItem(cellCfg.r)[1]
    local itemSp = parent:getChildByTag(1001)
    if itemSp then
        itemSp:removeFromParentAndCleanup(true)
        itemSp = nil
    end
    local canGetNum = rInfo.num
    if cellLv > 0 and cellCfg.nums then
        canGetNum = cellCfg.nums[cellLv]
    end
    rInfo.num = canGetNum
    local rIconSize = 55
    local rSp = G_getItemIcon(rInfo,rIconSize,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
    if rSp then
        rSp:setAnchorPoint(ccp(0.5, 0.5))
        rSp:setPosition(getCenterPoint(parent))
        rSp:setTouchPriority(-(self.layerNum-1)*20-2)
        rSp:setTag(1001)
        parent:addChild(rSp)
    end
    if rSp and rInfo.type == "p" then
        G_showPropDetail2(rInfo.key,rSp,nil,nil,self.layerNum+1,88,0, -326, nil, -(self.layerNum - 1) * 20 - 3)
    end
end

-- 隐藏
function acFhjtbTab1:hideSelectContent()
    if self.selectTouchBg and tolua.cast(self.selectTouchBg, "LuaCCScale9Sprite") then
        self.selectTouchBg:setPositionX(999999)
    end
end

-- 显示
function acFhjtbTab1:showSelectContent()
    if self.selectTouchBg and tolua.cast(self.selectTouchBg, "LuaCCScale9Sprite") then
        self.selectTouchBg:setPositionX(G_SW/2)
    end
end

-- 选择如意骰子点数的展示部分
function acFhjtbTab1:initSelectContent()
    local function bgTouch()
        self:hideSelectContent()
    end
    local selectTouchBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH/2), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5,0.5), childNum=101, opacity=0, touchNum=10, layerNum=self.layerNum, callFun=bgTouch})
    self.selectTouchBg = selectTouchBg

    local dice = "ac_fhjtb_pointSelectBg.png"
    local vo = acFhjtbVoApi:getAcVo()
    if vo and vo.acCfg and (vo.acCfg.version == 3 or vo.acCfg.version == 4) then
        dice = "ac_fhjtb_pointSelectBg_v3.png"
    end
    local diceBg = G_addSp(selectTouchBg, ccp(G_getW(selectTouchBg), 130), dice, {anchorCcp=ccp(1, 0), childNum=1})
    -- 可供选择的骰子的点数图标
    local function diceTouch(object,name,tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local selectNum=tag-2000
        self:throwDiceFunc(2, selectNum)
    end
    local beginX = 30
    local spW = 65
    local spInterval = 0
    local spY = G_getH(diceBg) - 5
    for i = 1, 6, 1 do
        local spX = beginX + spW/2 + (i-1)*(spW + spInterval)
        local sp = G_addSp(diceBg, ccp(spX, spY), "ac_fhjtb_dice"..i..".png", {anchorCcp=ccp(0.5, 1), touchNum=11, layerNum=self.layerNum, callFun=diceTouch, tag=2000+i})
        sp:setScale(spW/G_getW(sp))
    end
    -- 一行描述
    local descLb1 = G_addWrapLb(diceBg, ccp(G_getW(diceBg)/2, 5), getlocal("ac_fhjtb_lb_selectDesc"), G_getLS(20, 16), G_getW(diceBg) - 10, {anchorCcp=ccp(0.5, 0), lbType="center", fColor=ccc3(197, 200, 205)})

    self:hideSelectContent()
end

function acFhjtbTab1:throwDiceFunc(tag, targetNum) -- 1 普通投掷 2 精准投掷
    if self.btnThrow1 then
        self.btnThrow1:setEnabled(false)
    end
    if self.btnThrow2 then
        self.btnThrow2:setEnabled(false)
    end
    local function reqcallBack(sData)
        -- 目标点数
        local diceNum -- 骰子点数
        local rDiceNum-- 实际行动点数
        local targetPos
        local rewardInfo
        if sData.data.dice_v and sData.data.t_dice_v then
            diceNum = sData.data.dice_v
            rDiceNum = sData.data.t_dice_v
        end

        if sData.data.fhjtb.stay then
            targetPos = sData.data.fhjtb.stay
        end

        if tag == 2 then
            self:hideSelectContent()
        end

        if self.achiRP then
            local hasR = acFhjtbVoApi:checkHasAchiR()
            self.achiRP:setVisible(hasR)
        end

        self:dicePlayEff(diceNum, rDiceNum, targetPos, sData)
    end
    acFhjtbVoApi:throwDice(tag, reqcallBack, targetNum)
end

-- 骰子转的动画 resultNum -- 扔出来的点数 rDiceNum -- 实际走的点数 targetPos -- 目标位置
function acFhjtbTab1:dicePlayEff(resultNum, rDiceNum, targetPos, sData)
    local dicePic = "ac_xytz_dice5.png"
    if resultNum then
        dicePic = "ac_xytz_dice"..resultNum..".png"
    end

    local function diceEndFunction()

        self.diceSp:removeFromParentAndCleanup(true)
        self.diceSp=CCSprite:createWithSpriteFrameName(dicePic)
        self.diceSp:setAnchorPoint(ccp(0.5,0.5))
        self.diceSp:setPosition(ccp(G_SW/2, self.diceY))
        self.diceSp:setScale(0.5)
        self.bgLayer:addChild(self.diceSp, 4)

        -- 兔子跳
        self:jumpEff(rDiceNum, targetPos, sData)
    end

    local pzArr1=CCArray:create()
    for kk=1,4 do
        local nameStr="ac_xytz_dicePlay_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr1:addObject(frame)
    end
    local animation1=CCAnimation:createWithSpriteFrames(pzArr1)
    animation1:setDelayPerUnit(0.1)
    local actionArr1 = CCArray:create()
    actionArr1:addObject(CCAnimate:create(animation1))
    actionArr1:addObject(CCCallFunc:create(diceEndFunction))
    local dice1Seq=CCSequence:create(actionArr1)
    self.diceSp:runAction(dice1Seq)
end

-- 踩到格子上的光效
function acFhjtbTab1:showCellEff(cellIndex, sData, rewardInfo)
    local cellCfg = acFhjtbVoApi:getAcCfg("cellList")[cellIndex]
    -- 特殊的buff格子
    local cellSp = self.rCellList[cellIndex].sp
    if cellSp then
        local function effEnd()
            if cellCfg.cType ~= 4 and cellCfg.cType ~= 5 and rewardInfo then -- 直接给奖励的格子
                -- FormatItem2(rewardInfo, true, true)
                local rInfo = FormatItem(rewardInfo)
                for m,n in pairs(rInfo) do
                    if n.type ~= "fhj" then
                        G_addPlayerAward(n.type,n.key,n.id,n.num,nil,true)
                    end
                end
                G_showRewardTip(rInfo,true)

                self:refreshBuffNode()
                do return end
            end

            -- 当前所在位置的光圈提醒
            -- local pos = self.posTb[cellIndex]
            -- self.selectSp:setPosition(ccp(pos.x, pos.y))
            -- self.selectSp:setOpacity(255)

            local function bgTouchFunc()
                if self.wholeEffMaskBg and tolua.cast(self.wholeEffMaskBg, "LuaCCScale9Sprite") then
                    self.wholeEffMaskBg:stopAllActions()
                    self.wholeEffMaskBg:removeFromParentAndCleanup(true)
                    self.wholeEffMaskBg = nil
                end
            end

            self.wholeEffMaskBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH - 160), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, G_SH-160), {anchorCcp=ccp(0.5, 1), childNum=10, touchNum=12, opacity=0, layerNum=self.layerNum, callFun=bgTouchFunc})

            -- 半透明遮罩
            local effContainer = G_addScale9Sp(self.wholeEffMaskBg, getCenterPoint(self.wholeEffMaskBg), "ac_fhjtb_effMask.png", CCRect(80,142,1,1), CCSizeMake(G_getW(self.wholeEffMaskBg), G_getH(self.wholeEffMaskBg)), {anchorCcp=ccp(0.5, 0.5), childNum=1})
            effContainer:setOpacity(0)
            local effSpeed = 1/30

            local function removeEffMask() -- 背景渐出
                if self.wholeEffMaskBg and tolua.cast(self.wholeEffMaskBg, "LuaCCScale9Sprite") then
                    self.wholeEffMaskBg:removeFromParentAndCleanup(true)
                    self.wholeEffMaskBg = nil
                end
            end
            
            -- 背景渐入
            local delay = CCDelayTime:create(effSpeed * 5)
            local fadeIn = CCFadeTo:create(effSpeed * 5, 255)
            local containerSeq = G_getActionSequence({delay, fadeIn})
            effContainer:runAction(containerSeq)

            ---------------------- test ----------------------
            -- self:openBoxEff1(effContainer, "ac_fhjtb_itemIcon_p1.png")
            -- self:openBoxEff1(effContainer, "ac_fhjtb_itemIcon_p2.png")
            -- self:openBoxEff2(effContainer, "b1")
            -- self:openBoxEff2(effContainer, "b3")
            -- self:openBoxEff2(effContainer, "b4")
            -- self:openBoxEff3(effContainer, "b1", "ac_fhjtb_itemIcon_b1.png")
            -- self:openBoxEff3(effContainer, "b3", "ac_fhjtb_itemIcon_b3.png")
            -- self:openBoxEff3(effContainer, "b4", "ac_fhjtb_itemIcon_b4.png")
            -- do return end
            ---------------------- test ----------------------

            -- 直接给骰子的
            local rewardGet = FormatItem(rewardInfo)[1]
            if rewardGet and rewardGet.type == "fhj" and (rewardGet.key == "p1" or rewardGet.key == "p2") then
                -- 宝箱开启，展示骰子道具图标
                self:openBoxEff1(effContainer, rewardGet.pic, rewardInfo)
                do return end
            end

            -- 其他的
            if cellCfg.cType == 4 and cellCfg.bid then -- 固定类型的buff
                -- 直接展示buff特效
                self:openBoxEff2(effContainer, cellCfg.bid)
            elseif cellCfg.cType == 5 then -- 随机buff箱子
                -- 开箱子展示图标后播放buff特效
                local showBid = sData.data.buff_client
                if showBid and SizeOfTable(showBid) > 0 then
                    local buffIconStr = "ac_fhjtb_itemIcon_"..showBid[1]..".png"
                    self:openBoxEff3(effContainer, showBid[1], buffIconStr)
                end
            end

        end
        local realCenter = ccp(getCenterPoint(cellSp).x,getCenterPoint(cellSp).y+5)
        local cellEff = G_addOneEff(cellSp, realCenter, 6, "ac_fhgtb_rabbitJump_",{startIdx=0,scale = 1,delay=0.1,isOne=true,callBack=effEnd})
        G_setBlendFunc(cellEff, GL_SRC_ALPHA, GL_ONE)
    end
end

-- 三种开箱效果
-- 1、开箱后只展示buff图标（随机获得骰子的效果）
function acFhjtbTab1:openBoxEff1(parent, buffIconStr, rewardInfo)
    -- 宝箱背景
    local boxBgSp = G_addOneEff(parent, getCenterPoint(parent), 9, "ac_fhgtb_boxOpen1_",{startIdx= 0,scale = 1,delay=0.1,isOne=true,isRemove=false})
    G_setBlendFunc(boxBgSp, GL_SRC_ALPHA, GL_ONE)
    local function removeEffMask() -- 动画背景渐出
        if rewardInfo then
            FormatItem2(rewardInfo, nil, true)
        end

        if self.wholeEffMaskBg and tolua.cast(self.wholeEffMaskBg, "LuaCCScale9Sprite") then
            self.wholeEffMaskBg:removeFromParentAndCleanup(true)
            self.wholeEffMaskBg = nil
        end

        self:refreshBuffNode()
    end
    -- 宝箱
    local animArr=CCArray:create()
    local frame
    for i=0, 11 do
        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_fhgtb_boxOpen_"..i..".png")
        if frame then
           animArr:addObject(frame)
        end
    end
    local boxSp = CCSprite:createWithSpriteFrameName("ac_fhgtb_boxOpen_0.png")
    boxSp:setAnchorPoint(ccp(0.5,0.5))
    boxSp:setPosition(getCenterPoint(parent))
    parent:addChild(boxSp, 2)
    local animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(0.1)
    boxSp:runAction(G_getActionSequence({CCAnimate:create(animation), CCDelayTime:create(0.2)}))

    -- buff图标
    if buffIconStr then -- 展示buff图标
        local buffIcon = G_addSp(parent, getCenterPoint(parent), buffIconStr, {anchorCcp=ccp(0.5,0.5), childNum=3})
        buffIcon:setScale(0.3)
        buffIcon:setOpacity(0)

        -- 图标出现
        local scaleTo1 = CCScaleTo:create(0.3, 1.2)
        local fadeTo1 = CCFadeTo:create(0.3, 255)
        local scaleTo2 = CCScaleTo:create(0.3, 1)
        local fadeTo2 = CCFadeTo:create(0.9, 0)
        local iconSpawn1 = G_getActionSpawn({scaleTo1, fadeTo1})
        local iconSpawn2 = G_getActionSpawn({scaleTo2, fadeTo2})
        buffIcon:runAction(G_getActionSequence({CCDelayTime:create(0.6), iconSpawn1, iconSpawn2, CCCallFunc:create(removeEffMask)}))
    end
end

-- 2、直接展示buff特效（固定buff，除了b2）
function acFhjtbTab1:openBoxEff2(parent, bid)
    -- 宝箱背景
    local boxBgSp = G_addOneEff(parent, getCenterPoint(parent), 9, "ac_fhgtb_boxOpen1_",{startIdx= 0,scale=1,delay=0.1,isOne=true,childNum=1})
    G_setBlendFunc(boxBgSp, GL_SRC_ALPHA, GL_ONE)

    -- buff效果
    local function removeEffMask() -- 动画背景渐出
        if self.wholeEffMaskBg and tolua.cast(self.wholeEffMaskBg, "LuaCCScale9Sprite") then
            self.wholeEffMaskBg:removeFromParentAndCleanup(true)
            self.wholeEffMaskBg = nil
        end

        self:refreshBuffNode()
    end
    -- buff效果
    -- local buffEffSp = G_addOneEff(parent, getCenterPoint(parent), 9, "ac_fhgtb_bEff_"..bid.."_",{startIdx=0,scale=1,delay=0.1,isOne=true,childNum=2,callBack=removeEffMask})
    -- G_setBlendFunc(buffEffSp, GL_SRC_ALPHA, GL_ONE)
    -- G_setBlendFunc(buffEffSp, GL_ONE, GL_ONE)

    local buffEffSp
    local animArr=CCArray:create()
    local frame
    for i=0, 9 do
        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_fhgtb_bEff_"..bid.."_"..i..".png")
        if frame then
           animArr:addObject(frame)
        end
    end
    buffEffSp = CCSprite:createWithSpriteFrameName("ac_fhgtb_bEff_"..bid.."_0.png")
    buffEffSp:setAnchorPoint(ccp(0.5,0.5))
    buffEffSp:setPosition(getCenterPoint(parent))
    parent:addChild(buffEffSp, 3)
    local animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(0.1)
    buffEffSp:runAction(G_getActionSequence({CCAnimate:create(animation), CCDelayTime:create(0.2), CCCallFunc:create(removeEffMask)}))
end

-- 3、开箱子展示图标后播放buff特效（随机buff）
function acFhjtbTab1:openBoxEff3(parent ,bid, buffIconStr)
    local boxBgSp = G_addOneEff(parent, getCenterPoint(parent), 9, "ac_fhgtb_boxOpen1_",{startIdx= 0,scale = 1,delay=0.1,isOne=true,isRemove=false})
    G_setBlendFunc(boxBgSp, GL_SRC_ALPHA, GL_ONE)

    -- 宝箱
    local function removeEffMask() -- 动画背景渐出
        if self.wholeEffMaskBg and tolua.cast(self.wholeEffMaskBg, "LuaCCScale9Sprite") then
            self.wholeEffMaskBg:removeFromParentAndCleanup(true)
            self.wholeEffMaskBg = nil
        end

        self:refreshBuffNode()
    end
    -- 宝箱
    local animArr=CCArray:create()
    local frame
    for i=0, 11 do
        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_fhgtb_boxOpen_"..i..".png")
        if frame then
           animArr:addObject(frame)
        end
    end
    local boxSp = CCSprite:createWithSpriteFrameName("ac_fhgtb_boxOpen_0.png")
    boxSp:setAnchorPoint(ccp(0.5,0.5))
    boxSp:setPosition(getCenterPoint(parent))
    parent:addChild(boxSp, 2)
    local animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(0.1)
    local function removeBox()
        if boxSp then
            boxSp:removeFromParentAndCleanup(true)
            boxSp = nil
        end
    end
    boxSp:runAction(G_getActionSequence({CCAnimate:create(animation), CCDelayTime:create(0.2), CCCallFunc:create(removeBox)}))

    -- buff效果
    if bid then
        local buffEffSp
        local animArr=CCArray:create()
        local frame
        for i=0, 9 do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_fhgtb_bEff_"..bid.."_"..i..".png")
            if frame then
               animArr:addObject(frame)
            end
        end
        buffEffSp = CCSprite:createWithSpriteFrameName("ac_fhgtb_bEff_"..bid.."_0.png")
        buffEffSp:setAnchorPoint(ccp(0.5,0.5))
        buffEffSp:setPosition(getCenterPoint(parent))
        parent:addChild(buffEffSp, 3)
        local animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.1)
        buffEffSp:runAction(G_getActionSequence({CCDelayTime:create(1.2), CCAnimate:create(animation), CCDelayTime:create(0.2), CCCallFunc:create(removeEffMask)}))
    end
end

-- 兔子跳的动画
function acFhjtbTab1:jumpEff(stepNum, targetPosIndex, sData)
    local function endEff()
        self:updateUI()
        self.stayPosIndex = targetPosIndex

        self:refreshRCell(self.stayPosIndex)

        local rewardInfo
        if sData.data.reward then
            rewardInfo = sData.data.reward
        end

        if self.btnThrow1 then
            self.btnThrow1:setEnabled(true)
        end
        if self.btnThrow2 then
            self.btnThrow2:setEnabled(true)
        end

        self:showCellEff(targetPosIndex, sData, rewardInfo)
    end
    if self.seleceFlag == "1" then -- 跳过动画，直接到达目标点
        local curPos = self.posTb[targetPosIndex]
        self.rabbitSp:setPosition(ccp(curPos.x, curPos.y + 25))
        endEff()
    else
        -- self.selectSp:setOpacity(0)
        local curPos = self.stayPosIndex
        local cellCfg = self.rCellList[curPos].cellCfg
        if cellCfg.nextCid ~= targetPosIndex then
            local begin = self.posTb[curPos]
            local target = self.posTb[cellCfg.nextCid]
            self:rabbitJumpFunc(ccp(begin.x, begin.y + 25), ccp(target.x, target.y + 25), cellCfg.nextCid, targetPosIndex, sData)
        else
            local function moveEndFun()
                endEff()
            end
            local mvTo=CCMoveTo:create(0.1, ccp(self.posTb[targetPosIndex].x, self.posTb[targetPosIndex].y + 40))
            local mvTo1=CCMoveTo:create(0.5, self.posTb[targetPosIndex])
            local callFunc=CCCallFunc:create(moveEndFun)
            local seq=G_getActionSequence({mvTo, callFunc})
            self.rabbitSp:runAction(seq)
        end
    end
end

function acFhjtbTab1:rabbitJumpFunc(beginPos, targetPos, nextCid, targetPosIndex, sData)
    local function moveEndFun()
        -- 刷新跳过的点的等级信息
        self:refreshRCell(nextCid)

        self.stayPosIndex = nextCid
        self:jumpEff(nil, targetPosIndex, sData)
        local str = "ac_fhgtb_fog"
        local eMaxNum = 8
        local offset = 0
        local vo = acFhjtbVoApi:getAcVo()
        local blendInfo={GL_SRC_ALPHA,GL_ONE}
        if vo.acCfg.version == 5 then       --目前只有版本5换了这个特效
            offset = 20
            eMaxNum = 7
            str = "ac_fhgtb_fog_v5_"
            blendInfo={GL_SRC_ALPHA,GL_ONE_MINUS_SRC_ALPHA}
        end --
        G_addOneEff(self.rabbitSp,ccp(self.rabbitSp:getContentSize().width/2,offset),eMaxNum,str,{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo= blendInfo})
    end
    local mvTo=CCMoveTo:create(0.1, ccp(targetPos.x, targetPos.y + 40))
    local mvTo1=CCMoveTo:create(0.5, targetPos)
    local callFunc=CCCallFunc:create(moveEndFun)
    local seq=G_getActionSequence({mvTo, mvTo1, callFunc})
    self.rabbitSp:runAction(seq)
end

-- 更新进度奖励信息
function acFhjtbTab1:refreshScheduleInfo()
    if self.scheduleDataBg and tolua.cast(self.scheduleDataBg, "LuaCCScale9Sprite") then
        self.scheduleDataBg:removeFromParentAndCleanup(true)
        self.scheduleDataBg = nil
    end
    local scheduleDataBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH - 458), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW - 40, 240), {anchorCcp=ccp(0.5,0.5), childNum=3, opacity=0})
    self.scheduleDataBg = scheduleDataBg

    local centerX = G_getW(scheduleDataBg)/2
    -- 当前进度信息
    local curSchduleItemNum = acFhjtbVoApi:getScheduleValue()
    local scheDuleRewardNum, nextScheduleRInex, nextScheduleNum, isReachMax = acFhjtbVoApi:getScheduleRewardNum()
    local lastScheduleNum = 0 -- 上一个阶段的奖励领取需要的进度值
    if nextScheduleRInex > 1 then
        lastScheduleNum = acFhjtbVoApi:getAcCfg("rewardList")[nextScheduleRInex - 1].need
    end
    -- 进度条
    local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("ac_fhjyb_pro.png"));
    loadingProgress:setType(kCCProgressTimerTypeRadial);
    loadingProgress:setPercentage((curSchduleItemNum - lastScheduleNum)/(nextScheduleNum - lastScheduleNum) * 100);
    loadingProgress:setAnchorPoint(ccp(0.5,0.5));
    loadingProgress:setPosition(getCenterPoint(scheduleDataBg))
    scheduleDataBg:addChild(loadingProgress, 2)

    local loadingBg = CCSprite:createWithSpriteFrameName("ac_fhjyb_proBg.png");
    loadingBg:setAnchorPoint(ccp(0.5,0.5));
    loadingBg:setPosition(getCenterPoint(scheduleDataBg));
    scheduleDataBg:addChild(loadingBg, 1);

    -- 进度奖励领取按钮

    local function getNextScheduleReward()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if isReachMax == true and scheDuleRewardNum <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_fhjtb_lb_canNotRewardTips"),28)
            do return end
        end
        local nextRewardIndex = acFhjtbVoApi:getNextStageRIndex()
        if nextRewardIndex ~= nil then
            local btnEnabled = (scheDuleRewardNum > 0)
            local function btnCallFunc()
                if scheDuleRewardNum > 0 then
                    local function reqCallBack()
                        self:refreshScheduleInfo()
                    end
                    acFhjtbVoApi:getScheduleReward(reqCallBack, nextRewardIndex)
                end
            end

            local rCfg = acFhjtbVoApi:getAcCfg("rewardList")[nextRewardIndex]
            G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), getlocal("daily_scene_get"), btnCallFunc,{},{rCfg.r}, getlocal("ac_fhjtb_lb_scheduleRewardTitle"), nil, btnEnabled)
        end

    end
    local eggStr = "ac_fhjtb_eggIcon.png"
    local vo = acFhjtbVoApi:getAcVo()
    if vo and vo.acCfg.version >= 2 then
        eggStr = "ac_fhjtb_eggIcon_v"..vo.acCfg.version..".png"
    end
    local boxBtn, boxMenu = G_addBtn(scheduleDataBg, self.layerNum, ccp(G_getW(scheduleDataBg)/2, G_getH(scheduleDataBg)/2 + 5), "", eggStr, eggStr, getNextScheduleReward, {anchorCcp=ccp(0.5, 0.5), childNum=3})
    -- 彩蛋的光效
    if scheDuleRewardNum > 0 then
        local effStr = "ac_fhgtb_eggEff_"
        if vo and vo.acCfg.version >= 2 then
            effStr = "ac_fhgtb_eggEff_v"..vo.acCfg.version.."_"
            if vo.acCfg.version == 4 then
                effStr = "ac_fhgtb_eggEff_v3_"
            end
            if vo.acCfg.version == 6 then
                effStr = "ac_fhgtb_eggEff_v5_"
            end
        end
        local eggEffSp = G_addOneEff(boxBtn, getCenterPoint(boxBtn), 9, effStr,{startIdx= 0, scale = 1,delay=0.1})
        if vo and vo.acCfg.version == 3 then
            local center = getCenterPoint(boxBtn)
            eggEffSp:setPosition(center.x+5,center.y+20)
        end
        G_setBlendFunc(eggEffSp, GL_SRC_ALPHA, GL_ONE)
    end
    -- 可领取的进度奖励个数
    local boxNumStr = " "
    if scheDuleRewardNum > 0 then
        boxNumStr = "x"..scheDuleRewardNum
    end
    local boxNumLb = G_addLb(boxBtn, ccp(G_getW(boxBtn)/2, 20), boxNumStr, 20, {anchorCcp=ccp(0.5, 1)})
    -- 当前进度道具的数量
    local nodeY = loadingBg:getPositionY() - G_getH(loadingBg)/2 - 10
    local nodeW = 0
    local sNode = CCNode:create()
    sNode:setAnchorPoint(ccp(0.5, 0.5))

    local itemIconSize = 40
    local itemCfg = acFhjtbVoApi:getAcCfg("acProp2")
    local sItemInfo = FormatItem(itemCfg)[1]
    local itemSp = G_getItemIcon(sItemInfo,itemIconSize,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
    if itemSp then
        itemSp:setAnchorPoint(ccp(0, 0.5))
        itemSp:setPosition(nodeW, 0)
        itemSp:setTouchPriority(-(self.layerNum-1)*20-2)
        sNode:addChild(itemSp)
        nodeW = nodeW + itemIconSize
    end
    local boxSceduleLb = G_addLb(sNode, ccp(nodeW, 0), getlocal("ac_redbagback_lb3", {curSchduleItemNum, nextScheduleNum}), 20, {anchorCcp=ccp(0,0.5)})
    nodeW = nodeW + G_getW(boxSceduleLb)

    sNode:setContentSize(CCSizeMake(nodeW,1))
    sNode:setPosition(ccp(centerX, nodeY))
    scheduleDataBg:addChild(sNode)
end

function acFhjtbTab1:updateUI()
    if self:checkCanRefresh() == true then
        self:refreshScheduleInfo()
        self:initBtns()
    end
end

