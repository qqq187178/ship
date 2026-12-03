-- 间谍技能使用弹板
spySkillListSD=newSmallDialog:new()

function spySkillListSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    self.selectSkillId = "s1"
    self.cdNodeTb = {}

	return nc
end

function spySkillListSD:disposeOther()
    self.cdNodeTb = nil
end

function spySkillListSD:initOtherParams(params)
    if params and params.selectSkillId then
        self.selectSkillId = params.selectSkillId
    end
end

function spySkillListSD:initContent()
    G_addSp(self.bgLayer, ccp(self.dialogWidth*0.5, self.dialogHeight-50), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1), childNum=0, noTouch=true})

    self.eachLineNum = 4
    self.skillNum = SizeOfTable(spyVoApi:getCfg("skill"))
    self.cellHeight = 100
    self.tvSelectTb = {}
    self.tvCdLbTb = {}
    self.tvActiveLbTb = {}
    -- 技能tv
    local tvY = 265
    local tvH = self.dialogHeight - 60 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,tvY)
    self.tv:setMaxDisToBottomOrTop(20)
    self.bgLayer:addChild(self.tv,2)
    -- 使用按钮
    self:refreshUseNode()

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY + tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=6})

end

function spySkillListSD:refreshUseNode()
    if self.btnNode and G_isNull(self.btnNode) == false then
        self.btnNode:removeFromParentAndCleanup(true)
        self.btnNode = nil
    end
    self.btnNode = CCNode:create()
    self.btnNode:setAnchorPoint(ccp(0, 0))
    self.btnNode:setPosition(ccp(0, 0))
    self.btnNode:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.bgLayer:addChild(self.btnNode, 4)

    local cData, sData = spyVoApi:getSkillInfo(self.selectSkillId)
    local nameStr, descStr, unlockDescStr = spyVoApi:getSkillNameAndDesc(self.selectSkillId)
    local lbSize = G_getLS(20,16)
    local lv = sData[1]

    -- 技能描述底
    local skillDescBg = G_addScale9Sp(self.btnNode, ccp(self.dialogWidth/2, 115), "newUI_bkg9.png", CCRect(14, 14, 2, 2), CCSizeMake(self.dialogWidth-30, 140), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, touchNum=7})
    -- 图标
    local iconW = 90
    local skillIcon = G_addSp(skillDescBg, ccp(60, G_getH(skillDescBg)-60), cData[1], {anchorCcp=ccp(0.5, 0.5), noTouch=true})
    skillIcon:setScale(iconW/G_getW(skillIcon))
    local lbX = G_getPx(skillIcon)+iconW/2+15

    -- 名字
    local nameLb = G_addLb(skillDescBg,ccp(lbX, G_getH(skillDescBg)-25), nameStr, lbSize, {fColor=G_subTitleColor,anchorCcp=ccp(0,0.5)})

    -- 等级
    local lvStr = G_LV()..lv
    if lv < 1 then
        lvStr = getlocal("alien_tech_used_status_3")
    end
    local lvLb = G_addLb(skillDescBg, ccp(G_getPx(nameLb)+G_getW(nameLb)+10, G_getPy(nameLb)), lvStr, lbSize, {anchorCcp=ccp(0, 0.5), childNum=2})
    if lv < 1 then
        lvLb:setColor(G_ColorRedFlower)
    end
    
    -- 描述
    local desLb = G_addWrapLb(skillDescBg,ccp(lbX, 85), descStr, lbSize-2,370, {anchorCcp=ccp(0,1),lbType="left"})

    -- 使用按钮
    local function useSkill()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if lv < 1 then
            local spyIdx = spyVoApi:getSpyIdxBySkillKey(self.selectSkillId)
            if spyIdx == nil then
                do return end
            end
            if spyVoApi:getTrialStatus(spyIdx) ~= 4 then
                G_showTipsDialog(getlocal("spy_skill_prompt1",{spyVoApi:getSpyNameStr(spyIdx)}))
                do return end
            end
            spyVoApi:showSpyTrainDiaog(spyIdx, self.layerNum)
            self:close()
            do return end
        end
        local function rCallBack()
            self:refreshSkill()
            if self.selectSkillId == "s1" then
                if cData[2] and cData[2][lv] and cData[2][lv].para1 then
                    G_showAddEnergyAciton(cData[2][lv].para1,self.layerNum+2,true)
                end
            end
        end
        spyVoApi:useSkill(rCallBack, self.selectSkillId)
    end
    local btnStr, btnPic = getlocal("use"), "newUI_btn4.png"
    local btnFlag = true
    if lv < 1 then
        btnStr = getlocal("activity_fbReward_unlock")
        btnPic = "newUI_btn5.png"
    elseif sData[3] > 0 and base.serverTime < sData[3] then
        btnStr = getlocal("spy_skill_cd")
        btnFlag = false
    end
    local btnUse = G_addBtn(self.btnNode, self.layerNum, ccp(self.dialogWidth/2, 50), btnStr, btnPic, btnPic, useSkill, {anchorCcp=ccp(0.5, 0.5), touchNum=7})
    btnUse:setEnabled(btnFlag)
    -- 解锁条件
    if lv < 1 then -- 解锁条件
        G_addWrapLb(btnUse,ccp(G_getW(btnUse)/2, 70), unlockDescStr, lbSize, 330, {fColor=ccc3(227, 139, 105),anchorCcp=ccp(0.5, 0.5),lbType="center"})
    end

    if self.tvSelectTb then
        for k, v in pairs(self.tvSelectTb) do
            if G_checkIsSameString(self.selectSkillId, k) == true then
                v:setVisible(true)
            else
                v:setVisible(false)
            end
        end
    end
end

function spySkillListSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return math.ceil(self.skillNum/self.eachLineNum)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(self.dialogWidth, self.cellHeight) 
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local beginX = 40
        local iconW = 90

        local function iconTouch(a, b, tag)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            self.selectSkillId = "s"..tag
            self:refreshUseNode()
        end

        for i = 1, self.eachLineNum, 1 do
            local skillIndex = idx*self.eachLineNum + i
            if skillIndex <= self.skillNum then
                local skillKey = "s"..skillIndex
                local cData, sData = spyVoApi:getSkillInfo(skillKey)

                -- 图标
                local skillIcon = G_addSp(cell, ccp(beginX + (i-1)*125, self.cellHeight/2), cData[1], {anchorCcp=ccp(0, 0.5), layerNum=self.layerNum, touchNum=3, callFun=iconTouch, tag=skillIndex})
                skillIcon:setScale(iconW/G_getW(skillIcon))

                -- 技能类型标志
                G_addSp(cell, ccp(G_getPx(skillIcon)+iconW/2, G_getPy(skillIcon)-iconW/2+1), "spy_skillType"..spyVoApi:getSkillType(skillKey)..".png", {anchorCcp=ccp(0.5, 0), noTouch=true})

                -- 技能等级
                G_addLb(cell, ccp(G_getPx(skillIcon)+iconW-5, G_getPy(skillIcon)-iconW/2+3), G_LV()..sData[1], 19, {anchorCcp=ccp(1, 0)})

                -- 冷却时间倒计时
                if sData[3] > 0 and base.serverTime < sData[3] then
                    local blackBg = G_addScale9Sp(cell, ccp(G_getPx(skillIcon)+iconW/2, G_getPy(skillIcon)), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(iconW,30), {anchorCcp=ccp(0.5,0.5), childNum=1, opacity=180})

                    local cdLb = G_addLb(cell, ccp(G_getPx(skillIcon)+iconW/2, G_getPy(skillIcon)), GetTimeStrForFleetSlot(sData[3]-base.serverTime), 20, {anchorCcp=ccp(0.5, 0.5),fColor=G_ColorRedFlower})
                    self.tvCdLbTb[skillKey] = cdLb
                end

                local selectSp = G_addSp(skillIcon, ccp(G_getW(skillIcon)/2,G_getH(skillIcon)/2), "newUI_select3.png", {anchorCcp=ccp(0.5, 0.5), noTouch=true, scale=1.3})
                self.tvSelectTb[skillKey] = selectSp

                local activeLeftTime = spyVoApi:getSkillActiveLeftTime(skillKey, sData)
                -- 生效时间倒计时
                if activeLeftTime and activeLeftTime > 0 then
                    local activeLb = G_addLb(cell, ccp(G_getPx(skillIcon)+iconW/2, G_getPy(skillIcon)-iconW/2-5), GetTimeStrForFleetSlot(activeLeftTime), 20, {anchorCcp=ccp(0.5, 1),fColor=G_newYellowColor})
                    self.tvActiveLbTb[skillKey] = activeLb
                end
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded" then
    end
end

function spySkillListSD:tick()

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    if self.pauseTick == true then
        do return end
    end

    if self.tvCdLbTb then
        for k, v in pairs(self.tvCdLbTb) do
            local cData, sData = spyVoApi:getSkillInfo(k)
            if sData[3] > 0 and base.serverTime < sData[3] then
                v:setString(GetTimeStrForFleetSlot(sData[3]-base.serverTime))
            else
                self:refreshSkill()
                do return end
            end
        end
    end    
    if self.tvActiveLbTb then
        for k, v in pairs(self.tvActiveLbTb) do
            local cData, sData = spyVoApi:getSkillInfo(k)
            local activeLeftTime = spyVoApi:getSkillActiveLeftTime(k, sData)
            if activeLeftTime and activeLeftTime > 0 then
                v:setString(GetTimeStrForFleetSlot(activeLeftTime))
            else
                self:refreshSkill()
                do return end
            end
        end
    end 
end

function spySkillListSD:refreshSkill()

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    self.pauseTick = true
    self.tvSelectTb = {}
    self.tvCdLbTb = {}
    if self.tv then
        self.tv:reloadData()
    end
    self:refreshUseNode()
    self.pauseTick = nil
end