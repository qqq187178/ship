-- 佣兵挑战 小怪信息
ybtzMonsterInfoDialog=commonDialog:new()

function ybtzMonsterInfoDialog:new(island, helpData)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.thisW = 460
    nc.thisH = 490

    nc.island = island
    nc.helpData = helpData -- 协助者的uid、名字

    G_ap("public/ybtz/ybtzImages")

	return nc
end

function ybtzMonsterInfoDialog:dispose()
    G_rp("public/ybtz/ybtzImages")
    G_rj("public/ybtz/ybtz_mapInfoBg"..self.mq..".png")
    
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function ybtzMonsterInfoDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end

    -- 界面关闭
    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end

    local function nilFunc()
    end

    self.bgLayer:setOpacity(0)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2), close);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5)
    self.bgLayer:addChild(touchDialogBg)

    -- 背景图
    self.mGrade = math.max(1, self.island.infoStation.g)
    self.mLv = math.max(1, self.island.infoStation.id)
    self.mq = ybtzVoApi:getGradeQualityIdx(self.mGrade)
    self.helpFlag = 0

    local mUid = self.island.ownerUid
    local selfUid = playerVoApi:getUid()
    local isSelfMonster = G_checkIsSameString(selfUid, mUid)
    if isSelfMonster == true then
        self.helpFlag = ybtzVoApi:getSelfMonsterHelpInfo()
    else
        if self.helpData and self.helpData[1] then
            self.helpFlag = self.helpData[1]
        end
    end

    self.bgSp = G_addSp_noPlist(self.bgLayer, "public/ybtz/ybtz_mapInfoBg"..self.mq..".png", ccp(G_SW*0.5, G_SH*0.5+85), {anchorCcp=ccp(0.5, 0.5), childNum=0})

    self:initContent()
end

function ybtzMonsterInfoDialog:initContent()
    -- 小怪id
    local pos = {self.island.x, self.island.y}
    self.mPos = pos
    local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()
    local expireTime = self.island.expireTime
    self.expireTime = expireTime

    local finderAid = self.island.infoStation.aid or 0 -- 发现者的军团id

    local bgW = G_getW(self.bgSp)
    local bgH = G_getH(self.bgSp)

    -- 小怪名字
    local mName = getlocal("ybtz_lb_mName")
    local titlePos = ccp(485, 295)
    local titleLb = G_addLb(self.bgSp, titlePos, mName,G_getLS(34,25),{anchorCcp=ccp(0.5, 0.5),bold=true, fColor=ccc3(235, 255, 244), childNum=2})
    local titleLb1 = G_addLb(self.bgSp, ccp(titlePos.x+2, titlePos.y-2), mName,G_getLS(34,25),{anchorCcp=ccp(0.5, 0.5),bold=true, fColor=ccc3(20, 40, 42), childNum=1})
    titleLb:setRotationX(15)
    titleLb1:setRotationX(15)

    -- 坐标
    local posLb = G_addLb(self.bgSp, ccp(bgW-5, 233), getlocal("search_base_report_desc_4", pos), G_getLS(20, 18), {anchorCcp=ccp(1, 0.5), childNum=3, fColor=G_ColorGreenNew})
   
    -- 等级
    local lvLb = G_addLb(self.bgSp, ccp(posLb:getPositionX()-G_getW(posLb)-5, posLb:getPositionY()), G_LV()..self.mLv, G_getLS(20, 18), {anchorCcp=ccp(1, 0.5), childNum=3})

    -- 消失时间
    self.leftTimeLb = G_addWrapLb(self.bgSp, ccp(15, lvLb:getPositionY()), "", G_getLS(20, 16), 300, {anchorCcp=ccp(0, 0.5),lbType="center",childNum=2})
    local lbStr = ""
    if expireTime and expireTime > base.serverTime then
        local timeStr = GetTimeStrForFleetSlot(expireTime - base.serverTime)
        lbStr = getlocal("ybtz_lb_escape", {timeStr})
    end
    self.leftTimeLb:setString(lbStr)

    -- 推荐战力
    local mCfg = ybtzVoApi:getMCfg(self.mGrade, self.mLv) -- 小怪配置
    local rTb = FormatItem(mCfg.r, nil, true)
    local recommendP = mCfg.force
    local recommendLb = G_addLb(self.bgSp, ccp(bgW/2, -23), getlocal("alienTower_proposePower", {FormatNumber(recommendP)}), G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5), childNum=4, fColor=ccc3(255, 255, 255)})

    -- 体力值
    local iconSize = 40
    local energyProp = ybtzVoApi:getEnergyPInfo()
    local energyIcon = G_addItem(self.bgSp,self.layerNum,ccp(450, recommendLb:getPositionY()),iconSize,energyProp,{isNoBg=true,isShowNum=false,anchorCcp=ccp(0,0.5),childNum=3})
    self.energyLb = G_addLb(self.bgSp, ccp(energyIcon:getPositionX()+iconSize, recommendLb:getPositionY()), getlocal("ac_redbagback_lb3", {energyNum, maxEnergyNum}), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})

    -- 加号（购买兵力值）
    local function addFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()
        if energyNum >= maxEnergyNum then
            G_showTipsDialog(getlocal("ybtz_tips_energyMax"))
            do return end
        end

        local gemCost = ybtzVoApi:getBuyEnergyCost()
        local function reqCallback()
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:refreshBtn()
                self:tick() -- 刷新兵力值展示
            end
        end
        local function onConfirm()
            ybtzVoApi:buyEnergy(reqCallback, gemCost)
        end
        local tipStr = getlocal("ybtz_tips_energyBuy", {gemCost, ybtzVoApi:getCfg("buy")})
        G_checkGem(gemCost,tipStr,self.layerNum+1,onConfirm)
    end
    local addBtn = G_addBtn(self.bgSp, self.layerNum, ccp(self.energyLb:getPositionX()+G_getW(self.energyLb)+10, self.energyLb:getPositionY()), "", "newUI_plus1.png", "newUI_plus1.png", addFunc, {anchorCcp=ccp(0, 0.5), scale=0.5, touchNum=4, tag=11})
    -- 下点兵力值恢复时间
    local energyTimeStr = ""
    if energyNum < maxEnergyNum then
        energyTimeStr = getlocal("ac_ylbd_lb_energyRe", {GetTimeStrWithMinUnit(nextRecoverTime)})
    end
    self.energyTimeLb = G_addWrapLb(self.bgSp, ccp(self.energyLb:getPositionX()+G_getW(self.energyLb)/2, self.energyLb:getPositionY()-G_getH(self.energyLb)/2-5), energyTimeStr, G_getLS(20, 16), G_getW(self.bgLayer)-20, {anchorCcp=ccp(0.5, 1),lbType="center",childNum=2,fColor=ccc3(227, 139, 105)})

    -- 怪物归属
    local ownerTitle = G_addLb(self.bgSp, ccp(bgW/2, 169), getlocal("ybtz_lb_ownerTitle"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
    self:refreshOwner()

    local mUid = self.island.ownerUid
    local selfUid = playerVoApi:getUid()
    local isSelfMonster = G_checkIsSameString(selfUid, mUid)

    local selfAlliance=allianceVoApi:getSelfAlliance()-- 自己的军团

    local canOperate = (isSelfMonster == true or (isSelfMonster == false and selfAlliance ~= nil and G_checkIsSameString(selfAlliance.aid, finderAid) and (self.helpFlag == 1 or G_checkIsSameString(selfUid, self.helpFlag))))

    if canOperate == false then
        G_addWrapLb(self.bgSp, ccp(bgW/2, recommendLb:getPositionY()-65), getlocal("ybtz_lb_noOperate"), G_getLS(20, 16), bgW-10, {anchorCcp=ccp(0.5, 0.5),lbType="center",childNum=2,fColor=G_ColorRed})
        do return end
    end

    self:refreshBtn()
end

function ybtzMonsterInfoDialog:refreshOwner()
    if self.ownerNode and G_isNull(self.ownerNode) == false then
        self.ownerNode:removeFromParentAndCleanup(true)
        self.ownerNode = nil
    end

    self.ownerNode = CCNode:create()
    self.ownerNode:setAnchorPoint(ccp(0.5, 0))
    self.ownerNode:setPosition(ccp(G_getW(self.bgSp)/2, 0))
    self.ownerNode:setContentSize(CCSizeMake(G_SW, 150))
    self.bgSp:addChild(self.ownerNode)

    local lbX1 = 240
    local lbX2 = 360
    local ownerY = 117
    local helperY = 73
    -- 发现者
    local ownerName = self.island.ownerName
    if self.island.ownerUid and G_checkIsSameString(playerVoApi:getUid(), self.island.ownerUid) then
        ownerName = playerVoApi:getPlayerName()
    end
    local ownerStr = getlocal("ybtz_lb_owner")
    G_addLb(self.ownerNode, ccp(lbX1, ownerY), ownerStr, G_getLS(20, 18), {anchorCcp=ccp(1, 0.5), childNum=3, fColor=ccc3(227, 139, 105)})
    G_addWrapLb(self.ownerNode, ccp(lbX2, ownerY), ownerName, G_getLS(20, 18), 260, {anchorCcp=ccp(0, 0.5),lbType="left",childNum=3, fColor=ccc3(227, 139, 105)})
    -- 协助者
    local helperName = getlocal("alliance_info_content")
    if self.helpData and self.helpData[2] then
        helperName = self.helpData[2]
    end
    local helperStr = getlocal("ybtz_lb_helper")
    G_addLb(self.ownerNode, ccp(lbX1, helperY), helperStr, G_getLS(20, 18), {anchorCcp=ccp(1, 0.5), childNum=3, fColor=ccc3(255, 255, 255)})
    G_addWrapLb(self.ownerNode, ccp(lbX2, helperY), helperName, G_getLS(20, 18), 260, {anchorCcp=ccp(0, 0.5),lbType="left",childNum=3, fColor=ccc3(255, 255, 255)})
end

function ybtzMonsterInfoDialog:hideMainUI()
end

function ybtzMonsterInfoDialog:refreshBtn()
    if self.btnNode and G_isNull(self.btnNode) == false then
        self.btnNode:removeFromParentAndCleanup(true)
        self.btnNode = nil
    end

    self.btnNode = CCNode:create()
    self.btnNode:setAnchorPoint(ccp(0.5, 1))
    self.btnNode:setPosition(ccp(G_getW(self.bgSp)/2, 0))
    self.btnNode:setContentSize(CCSizeMake(G_SW, 240))
    self.bgSp:addChild(self.btnNode)
    
    local mUid = self.island.ownerUid
    local selfUid = playerVoApi:getUid()
    local isSelfMonster = G_checkIsSameString(selfUid, mUid)

    local btnY = 130
    local lbY = -15
    local iconSize = 40
    -- 求助按钮
    if isSelfMonster == true then -- 自己的怪并且没有求助过
        local helpPInfo = ybtzVoApi:getHelpPInfo()
        local costNum = ybtzVoApi:getCfg("help")
        local ownNum = ybtzVoApi:getPropNum(helpPInfo.key)

        local function sendHelpMsg()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            -- 到领奖期了
            if ybtzVoApi:isRewardTime(true) == true then
                do return end
            end

            -- 道具不够
            local pNum = ybtzVoApi:getPropNum(helpPInfo.key)
            if pNum < costNum then
                G_showTipsDialog(getlocal("ac_gpsj_lb8", {helpPInfo.name}))
                do return end
            end
            -- 怪过期了
            if base.serverTime >= self.expireTime then
                G_showTipsDialog(getlocal("ybtz_tips_withoutBoss"))
                do return end
            end

            -- 没军团
            local selfAlliance=allianceVoApi:getSelfAlliance()
            if(selfAlliance==nil)then
                G_showTipsDialog(getlocal("ac_unitepower_tab1_lb5"))
                do return end
            end

            -- 已经求助过了
            if self.helpFlag > 0 then
                G_showTipsDialog(getlocal("yblz_tips_help"))
                do return end
            end

            local function refreshUI()
                self.helpFlag = 1
                self:refreshBtn()

                G_showTipsDialog(getlocal("newBestMixer_helpOk"))

                -- 发军团聊天
                base.lastSendTime=base.serverTime
                local channelType=3
                local sender=playerVoApi:getUid()
                local senderName=playerVoApi:getPlayerName()
                local message=getlocal("ybtz_lb_chatMsg")
                local params=playerVoApi:getPlayerDataForChatMsg(channelType,2,message)
                params["ybtzShareData"]={et=self.island.expireTime}

                local aid=playerVoApi:getPlayerAid()
                chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
                
                -- 向团员同步数据
                local mInfo = {
                    sender,
                    nil,
                    nil,
                    nil,
                    nil,
                    self.mGrade,
                    self.mLv,
                    self.expireTime,
                    1,
                    self.mPos[1],
                    self.mPos[2]

                }
                chatVoApi:sendUpdateMessage(172, {info = mInfo, finderUid=sender}, aid+1)

            end

            local function realInvite()
                ybtzVoApi:inviteOthers(refreshUI)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), realInvite, getlocal("dialog_title_prompt"), getlocal("yblz_tips_confirmInvite"), nil, self.layerNum + 1)
        end
        local btnHelp = G_addBtn(self.btnNode, self.layerNum, ccp(G_SW/2-160, btnY), "", "ybtz_btnHelp.png", "ybtz_btnHelp.png", sendHelpMsg, {anchorCcp=ccp(0.5, 0.5), touchNum=4})
        local lbHelp = G_addLb(btnHelp, ccp(G_getW(btnHelp)/2, lbY), getlocal("rebelReactor_lb40"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3, fColor=ccc3(255, 255, 255)})

        -- 道具消耗数量以及拥有数量
        local nodeW = 0
        local costNode = CCNode:create()
        costNode:setAnchorPoint(ccp(0.5,0.5))
        btnHelp:addChild(costNode, 3)

        local ownStr = getlocal("ac_redbagback_lb3", {FormatNumber(ownNum), costNum})
        -- 代币图标
        local itemIcon = G_addItem(costNode,self.layerNum,ccp(nodeW, 0),iconSize,helpPInfo,{isNoBg=true,isShowNum=false,anchorCcp=ccp(0,0.5),childNum=1,touchNum=3})

        nodeW = nodeW + iconSize
        -- 代币拥有数量
        local ownNumLb = G_addLb(costNode, ccp(nodeW, 0), ownStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        nodeW = nodeW + G_getW(ownNumLb)
        costNode:setContentSize(CCSizeMake(nodeW,1))
        costNode:setPosition(ccp(G_getW(btnHelp)/2, -53))
        if ownNum < costNum then
            ownNumLb:setColor(G_ColorRed)
        end
    end

    -- 进攻按钮、集结按钮
    if isSelfMonster == true or (isSelfMonster == false and self.helpFlag == selfUid) then -- 自己的或者自己协助的
        local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()
        local energyProp = ybtzVoApi:getEnergyPInfo()

        -- 进攻按钮
        local function showAttack()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            -- 领奖期
            if ybtzVoApi:isRewardTime(true) == true then
                do return end
            end

            local needNum = ybtzVoApi:getCfg("single")
            local helpFlag = 0
            if isSelfMonster == false then
                helpFlag = 1
            end
            -- 体力值不够
            if energyNum < needNum then
                G_showTipsDialog(getlocal("ac_gpsj_lb8", {energyProp.name}))
                do return end
            end

            require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
            local td = tankAttackDialog:new(self.island.type, self.island, 4, nil, nil, {help=helpFlag, reqCmd="troop.attack.ybtz"})
            local tbArr = {getlocal("AEFFighting"), getlocal("dispatchCard"), getlocal("repair")}
            local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("AEFFighting"), true, 7)
            sceneGame:addChild(dialog, 4)

            self:close()
        end
        local btnAtk = G_addBtn(self.btnNode, self.layerNum, ccp(G_getW(self.bgSp)/2, btnY), "", "ybtz_btnAttack.png","ybtz_btnAttack.png", showAttack, {anchorCcp=ccp(0.5,0.5)})
        btnAtk:setEnabled(base.serverTime<self.island.expireTime)
        self.btnAtk = btnAtk
        local lbAtk = G_addLb(btnAtk, ccp(G_getW(btnAtk)/2, lbY), getlocal("RankScene_attack"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3, fColor=ccc3(255, 255, 255)})

        -- 集结按钮
        local function gather()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            -- 领奖期
            if ybtzVoApi:isRewardTime(true) == true then
                do return end
            end

            local costCfg = ybtzVoApi:getCfg("asse")
            local needNum = costCfg[1]
            -- 体力值不够
            if energyNum < needNum then
                G_showTipsDialog(getlocal("ac_gpsj_lb8", {energyProp.name}))
                do return end
            end

            -- 没军团
            local selfAlliance=allianceVoApi:getSelfAlliance()
            if(selfAlliance==nil)then
                G_showTipsDialog(getlocal("ac_unitepower_tab1_lb5"))
                do return end
            end

            -- 发起集结
            local function showCallBack()
                self:close()
            end
            if armyGatherVoApi:checkCanGather(self.island.type) == true then
                armyGatherVoApi:showAttackEditTroopsDialog(self.layerNum+1,self.island,true,showCallBack)
            end

        end
        local btnGather = G_addBtn(self.btnNode, self.layerNum, ccp(G_SW/2+160, btnY), "", "ybtz_btnGather.png","ybtz_btnGather.png", gather, {anchorCcp=ccp(0.5,0.5)})
        self.btnGather = btnGather
        local lbGather = G_addLb(btnGather, ccp(G_getW(btnGather)/2, lbY), getlocal("BossBattle_toLiveBtn"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3, fColor=ccc3(255, 255, 255)})

        for i = 1, 2, 1 do
            local nodeW = 0
            local costNode = CCNode:create()
            costNode:setAnchorPoint(ccp(0.5,0.5))
            if i == 1 then
                btnAtk:addChild(costNode, 3)
            else
                btnGather:addChild(costNode, 3)
            end

            local pCost = ybtzVoApi:getCfg("single")
            local costCfg = ybtzVoApi:getCfg("asse")
            if i == 2 then
                pCost = costCfg[1]
            end
    
            local ownStr = getlocal("ac_redbagback_lb3", {FormatNumber(energyNum), pCost})
            -- 代币图标
            local itemIcon = G_addItem(costNode,self.layerNum,ccp(nodeW, 0),iconSize,energyProp,{isNoBg=true,isShowNum=false,anchorCcp=ccp(0,0.5),childNum=1,touchNum=3})
    
            nodeW = nodeW + iconSize
            -- 代币拥有数量
            local ownNumLb = G_addLb(costNode, ccp(nodeW, 0), ownStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1, tag=100})
            nodeW = nodeW + G_getW(ownNumLb)
            costNode:setContentSize(CCSizeMake(nodeW,1))
            costNode:setPosition(ccp(55, -53))
            if energyNum < pCost then
                ownNumLb:setColor(G_ColorRed)
            end

            self["attItemNode"..i] = costNode
        end
    end

end

function ybtzMonsterInfoDialog:tick()
    if ybtzVoApi:isOpen()==false then
        self:close()
        do return end
    end
    if self.energyTimeLb then
        local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()
        self.energyLb:setString(getlocal("ac_redbagback_lb3", {energyNum, ybtzVoApi:getCfg("str")}))
        if energyNum <= 0 then
            self.energyLb:setColor(G_ColorRed)
        elseif energyNum >= maxEnergyNum then
            self.energyLb:setColor(G_ColorGreenNew)
        end
        -- 下点兵力值恢复时间
        local timeStr = " "
        if energyNum < maxEnergyNum then
            timeStr = getlocal("armyGather_powerCd", {GetTimeStrWithMinUnit(nextRecoverTime), 1})
        end

        self.energyTimeLb:setString(timeStr)
    end

    for i = 1, 2, 1 do
        if self["attItemNode"..i] and G_isNull(self["attItemNode"..i]:getChildByTag(100)) == false then
            local costLb = tolua.cast(self["attItemNode"..i]:getChildByTag(100), "CCLabelTTF")

            local energyNum, nextRecoverTime, maxEnergyNum = ybtzVoApi:getEnergy()
            local pCost = ybtzVoApi:getCfg("single")
            local costCfg = ybtzVoApi:getCfg("asse")
            if i == 2 then
                pCost = costCfg[1]
            end
    
            local ownStr = getlocal("ac_redbagback_lb3", {FormatNumber(energyNum), pCost})
            costLb:setString(ownStr)

            costLb:setColor(pCost > energyNum and G_ColorRed or G_ColorWhite)
        end
    end

    if self.leftTimeLb then
        if self.expireTime and self.expireTime > 0 then
            if self.expireTime > base.serverTime then
                local timeStr = GetTimeStrForFleetSlot(self.expireTime - base.serverTime)
                local lbStr = getlocal("ybtz_lb_escape", {timeStr})
                self.leftTimeLb:setString(lbStr)

            else
                self.leftTimeLb:setString("")
                if self.btnAtk then
                    self.btnAtk:setEnabled(false)
                end
                if self.btnGather then
                    self.btnGather:setEnabled(false)
                end
                if self.mPos and self.mPos[1] and self.mPos[2] then
                    if worldScene.clayer~=nil then
                        worldScene:worldBaseTick()
                    end
                    worldBaseVoApi:removeBaseVo(self.mPos[1], self.mPos[2])
                end

                self:close()
            end

        end
    end
end