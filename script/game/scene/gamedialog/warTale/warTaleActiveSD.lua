warTaleActiveSD=newSmallDialog:new()

function warTaleActiveSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function warTaleActiveSD:disposeOther() 
    -- if self.mag and tolua.cast(self.mag, "CCNode") then
    --     G_removeMagnifier(self.mag)
    -- end
    -- self.mag = nil
end

function warTaleActiveSD:refreshOwnItemNode()
    if self.itemNode and tolua.cast(self.itemNode, "ccNode") then
        self.itemNode:removeFromParentAndCleanup(true)
        self.itemNode = true
    end

    local iconSize = 40
    local skItem = {me={p1=1}}

    local itemNode = CCNode:create()
    itemNode:setAnchorPoint(ccp(0.5,0.5))
    self.itemNode = itemNode
    self.bgSprite:addChild(itemNode, 5)

    local nodeW = 0
    -- 拥有
    local ownDescLb = G_addLb(itemNode, ccp(0, 0), getlocal("propOwned"), G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_ColorBlack})
    nodeW = nodeW + G_getW(ownDescLb) + 3
    -- 代币图标
    local itemInfo = FormatItem(skItem)[1]
    local iconSize = 40
    local upgradeItemIcon = G_getItemIcon(itemInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    upgradeItemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
    upgradeItemIcon:setAnchorPoint(ccp(0, 0.5))
    upgradeItemIcon:setPosition(ccp(nodeW, 0))
    itemNode:addChild(upgradeItemIcon, 1)
    nodeW = nodeW + iconSize

    -- 拥有数量
    local ownStr = "x"..FormatNumber(warTaleVoApi:getP1Num())
    local ownNumLb = G_addLb(itemNode, ccp(nodeW, 0), ownStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_ColorBlack})
    nodeW = nodeW + G_getW(ownNumLb)    

    itemNode:setContentSize(CCSizeMake(nodeW,1))
    itemNode:setPosition(ccp(nodeW/2 + 30, 100))
end

function warTaleActiveSD:refreshBtnContent()
    if self.btnNode and tolua.cast(self.btnNode, "ccNode") then
        self.btnNode:removeFromParentAndCleanup(true)
        self.btnNode = true
    end
    local nodeY = 100

    local maxLv = warTaleVoApi:getSkillMaxLv(self.dataTb.skill)

    -- 激活按钮
    if warTaleVoApi:getSubTaleIsUnlocked(self.dataTb.taleType) == true and maxLv > warTaleVoApi:getSkillLv(self.dataTb.skill) then
        local btnNode = CCNode:create()
        btnNode:setAnchorPoint(ccp(0.5,0.5))
        self.btnNode = btnNode
        self.bgSprite:addChild(btnNode, 5)

        local btnNodeW = self.bgW-10
        local btnY = 0
        local spSize = 40

        local vo = warTaleVoApi:getVo()
        local function checkCanUpGrade()
            if (FormatItem(warTaleVoApi:getCfg().skill[self.dataTb.skill][warTaleVoApi:getSkillLv(self.dataTb.skill)+1].ccost)[1].num) > (vo.props[FormatItem(warTaleVoApi:getCfg().skill[self.dataTb.skill][warTaleVoApi:getSkillLv(self.dataTb.skill)+1].ccost)[1].key] or 0) then
                return false
            elseif warTaleVoApi:getCfg().skill[self.dataTb.skill][warTaleVoApi:getSkillLv(self.dataTb.skill)+1].need > warTaleVoApi:getSubScore(self.dataTb.taleType) then
                return false
            elseif warTaleVoApi:getCfg().skill[self.dataTb.skill][warTaleVoApi:getSkillLv(self.dataTb.skill)+1].t then
                for k, v in pairs(warTaleVoApi:getCfg().skill[self.dataTb.skill][warTaleVoApi:getSkillLv(self.dataTb.skill)+1].t) do
                    if warTaleVoApi:getSkillLv(k) < v then
                        return false
                    end
                end
            elseif #warTaleVoApi:getCfg().skill[self.dataTb.skill] == warTaleVoApi:getSkillLv(self.dataTb.skill) then -- 最大等级了
                return false
            end
            return true
        end

        local function active()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            local function socketCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    warTaleVoApi:updateData(sData.data)
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alien_tech_upgrade_success"), 30)
                    -- self:closeNew()

                    -- 刷新技能信息
                    self:showSkBg1()
                    self:showSkBg2()
                    self:refreshOwnItemNode()
                    self:refreshBtnContent()
                    -- -- 描述信息
                    -- local needPoint = warTaleVoApi:getCfg().skill[self.dataTb.skill][warTaleVoApi:getSkillLv(self.dataTb.skill)+1].need
                    -- local havePoint = warTaleVoApi:getSubScore(self.dataTb.taleType)

                    -- if self.skLb1 then
                    --     local subTaleName = getlocal("warTale_subName"..self.dataTb.taleType)
                    --     self.skLb1:setString(getlocal("warTale_lb2",{needPoint, havePoint, subTaleName}))
                    --     if needPoint > havePoint then
                    --         self.skLb1:setColor(G_ColorRed)
                    --     end
                    -- end
                    -- if self.skLb2 then
                    --     local condition = warTaleVoApi:getCfg().skill[self.dataTb.skill][warTaleVoApi:getSkillLv(self.dataTb.skill)+1].t
                    --     if condition then
                    --         for k, v in pairs(condition) do -- 前置条件
                    --             self.skLb2:setString(getlocal("warTale_lb31",{getlocal("warTale_skillName_"..k),v}))
                    --             if warTaleVoApi:getSkillLv(k) < v then
                    --                 self.skLb2:setColor(G_ColorRed)
                    --             end
                    --         end
                    --     end
                    -- end
                end
            end	
            if checkCanUpGrade() == false then
                if warTaleVoApi:getP1Num() < tonumber(FormatItem(warTaleVoApi:getCfg().skill[self.dataTb.skill][warTaleVoApi:getSkillLv(self.dataTb.skill)+1].ccost)[1].num) then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_newTech_pNotEnought"), 30)
                else
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("cannot_build_up"), 30)
                end
            else
                socketHelper:warTaleUpgradeSkill(self.dataTb.skill,socketCallback)
            end
        end
        -- 条件描述
        local needPoint = warTaleVoApi:getCfg().skill[self.dataTb.skill][warTaleVoApi:getSkillLv(self.dataTb.skill)+1].need
        local havePoint = warTaleVoApi:getSubScore(self.dataTb.taleType)
        local subTaleName = getlocal("warTale_subName"..self.dataTb.taleType)
        local skLb1 = G_addWrapLb(self.btnNode, ccp(btnNodeW/2, btnY+25), getlocal("warTale_lb2",{needPoint, havePoint, subTaleName}), G_getLS(20, 18), self.bgW-30,{anchorCcp = ccp(0.5, 0),lbType="center",childNum=2, fColor=G_ColorBlack})
        if needPoint > havePoint then
            skLb1:setColor(ccc3(75, 24, 18))
        end

        local condition = warTaleVoApi:getCfg().skill[self.dataTb.skill][warTaleVoApi:getSkillLv(self.dataTb.skill)+1].t
        if condition then
            for k, v in pairs(condition) do -- 前置条件
                local skLb2 = G_addWrapLb(btnNode, ccp(btnNodeW/2, skLb1:getPositionY()+G_getH(skLb1)+5), getlocal("warTale_lb31",{getlocal("warTale_skillName_"..k),v}), G_getLS(20, 18), self.bgW-30,{anchorCcp = ccp(0.5, 0),lbType="center",childNum=2,fColor=G_ColorBlack})
                if warTaleVoApi:getSkillLv(k) < v then
                    skLb2:setColor(ccc3(75, 24, 18))
                end
            end
        end
        -- 激活按钮
        local btnActive = G_addBtn(self.btnNode, self.layerNum, ccp(btnNodeW/2, btnY), getlocal("activation"), "warTale_btn_lottery.png", "warTale_btn_lottery.png", active, {anchorCcp=ccp(0.5,0.5),childNum=1,touchNum=9})
        -- 激活消耗
        local costInfo = FormatItem(warTaleVoApi:getCfg().skill[self.dataTb.skill][warTaleVoApi:getSkillLv(self.dataTb.skill)+1].ccost)[1]
        local nodeW = 0
        local costNode = CCNode:create()
        costNode:setAnchorPoint(ccp(0.5,0.5))
        btnActive:addChild(costNode, 3)

        local costLb = G_addLb(costNode, ccp(nodeW, 0), getlocal("activity_tankjianianhua_Consume"), G_getLS(20, 18), {anchorCcp = ccp(0.5, 0.5),childNum=1, fColor=G_ColorBlack})
        nodeW = nodeW + G_getW(costLb) + 5
    
        local drawIcon = G_getItemIcon(costInfo, spSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
        drawIcon:setTouchPriority(-(self.layerNum-1)*20-4)
        drawIcon:setAnchorPoint(ccp(0, 0.5))
        drawIcon:setPosition(ccp(nodeW, 0))
        costNode:addChild(drawIcon, 2)
        nodeW = nodeW + spSize + 5
    
        local needLb = G_addLb(costNode, ccp(nodeW, 0), "x"..costInfo.num, G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=2, fColor=G_ColorBlack})
        nodeW = nodeW + G_getW(needLb)
        if warTaleVoApi:getP1Num() < costInfo.num then
            needLb:setColor(ccc3(75, 24, 18))
        end
        costNode:setContentSize(CCSizeMake(nodeW,1))
        costNode:setPosition(ccp(G_getW(btnActive)/2, -25))

        btnNode:setContentSize(CCSizeMake(btnNodeW,1))
        btnNode:setPosition(ccp(G_getW(self.bgSprite)/2, nodeY))
    end
end

function warTaleActiveSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setPosition(9999,9999)

    -- 背景图
    local bgSp = G_addSp_noPlist(self.bgLayer, "public/warTale/warTale_sdBg_M.png", ccp(self.dialogWidth/2,self.dialogHeight/2), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local bgH = G_getH(bgSp)
    self.bgSprite = bgSp
    self.bgH = bgH
    self.bgW = G_getW(bgSp)
    -- 关闭按钮
    local function closeFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
    end
    G_addBtn(bgSp, self.layerNum, ccp(516, bgH), "", "warTale_btnClose.png", "warTale_btnClose.png", closeFunc, {anchorCcp=ccp(0.5,0),childNum=1,touchNum=8})
    -- 标题
    self.titleLb:setVisible(false)
    local titleBg = G_addSp(bgSp, ccp(self.bgW/2, bgH-40), "warTale_sdTitleBg.png", {childNum=2,anchorCcp=ccp(0.5, 1)})
    
    local titleStr
    if warTaleVoApi:getSubTaleIsUnlocked(self.dataTb.taleType) == true then
        titleStr = getlocal("activation")
    else
        titleStr = getlocal("alliance_list_check_info")
    end
    G_addLb(titleBg, getCenterPoint(titleBg), titleStr, G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5)})

    -- 箭头
    G_addSp(self.bgSprite, ccp(self.bgW/2, self.bgH-215), "warTale_sdArrow.png", {childNum=10,anchorCcp=ccp(0.5,0.5)})
    
    -- 消耗道具拥有数量
    self:refreshOwnItemNode()
    
    -- 左侧技能信息
    self:showSkBg1()

    self.isLvMax = false
    -- 放大镜
    local function magTouch()
        self.isLvMax = (self.isLvMax == false) and true or false
        self:showSkBg2()
    end
    self.mag = G_addSp(self.bgSprite, ccp(422, self.bgH-223), "warTale_fangdajing.png", {childNum=9,anchorCcp=ccp(0.5, 0.5),touchNum=5,layerNum=self.layerNum,callFun=magTouch})

    self:showSkBg2()

    if #warTaleVoApi:getCfg().skill[self.dataTb.skill] == warTaleVoApi:getSkillLv(self.dataTb.skill) then
        do return end
    end

    self:refreshBtnContent()
end

function warTaleActiveSD:showSkBg1()
    if self ~= nil and self.skillBg1 ~= nil then
		self.skillBg1:removeFromParentAndCleanup(true)
		self.skillBg1 = nil
	end
    local iconSize = 100
    local skillBg1 = G_addScale9Sp(self.bgSprite, ccp(55, self.bgH-85), "warTale_activeBg.png", CCRect(105,30,2,2), CCSizeMake(211, 375), {anchorCcp=ccp(0, 1),childNum=1})
    -- 名字、等级
    G_addLb(skillBg1, ccp(G_getW(skillBg1)/2,G_getH(skillBg1)-16), getlocal("warTale_skillName_"..self.dataTb.skill).."  "..G_LV()..warTaleVoApi:getSkillLv(self.dataTb.skill), G_getLS(22, 18), {anchorCcp = ccp(0.5, 0.5),childNum=2})
    -- 技能图标
    warTaleVoApi:getSkillIcon(skillBg1, ccp(G_getW(skillBg1)/2, G_getH(skillBg1)-60-iconSize/2), self.dataTb.skill, iconSize, 1)

    if warTaleVoApi:getSkillLv(self.dataTb.skill) > 0 then
        local lbViewX = 15
        local desTv = G_addLabelView(skillBg1, self.layerNum, ccp(lbViewX, 5), CCSizeMake(G_getW(skillBg1)-lbViewX*2, 180), getlocal("warTale_skillDesc_"..self.dataTb.skill,warTaleVoApi:getSkillDescParam(self.dataTb.skill,warTaleVoApi:getSkillLv(self.dataTb.skill))), {fontsize=G_getLS(20, 18), fColor=ccc3(255,255,255), childNum=3, verticalTextAlignment=kCCVerticalTextAlignmentTop, lbType="left", fColor=G_ColorBlack})
        desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-9)
        desTv:setMaxDisToBottomOrTop(20)
    end
    self.skillBg1 = skillBg1
end

function warTaleActiveSD:showSkBg2()
    if self ~= nil and self.skillBg2 ~= nil then
		self.skillBg2:removeFromParentAndCleanup(true)
		self.skillBg2 = nil
	end

    local maxLv = warTaleVoApi:getSkillMaxLv(self.dataTb.skill)
    local curLv = warTaleVoApi:getSkillLv(self.dataTb.skill)

    self.skillBg2 = G_addScale9Sp(self.bgSprite, ccp(self.bgW-55, self.bgH-85), "warTale_activeBg.png", CCRect(105,30,2,2), CCSizeMake(211, 375), {anchorCcp=ccp(1, 1),childNum=1})
    -- 技能图标
    local iconSize = 100
    warTaleVoApi:getSkillIcon(self.skillBg2, ccp(G_getW(self.skillBg2)/2,G_getH(self.skillBg2)-60-iconSize/2), self.dataTb.skill, iconSize, 1)
        
    local level
    local topLbStr = ""
    if self.isLvMax == false then
        level = math.min(maxLv, warTaleVoApi:getSkillLv(self.dataTb.skill)+1)
        topLbStr = getlocal("warTale_skillName_"..self.dataTb.skill).."  "..G_LV()..level
    else
        level = maxLv
        topLbStr =  getlocal("warTale_skillName_"..self.dataTb.skill).."  "..G_LV()..level
        G_addLb(self.skillBg2, ccp(G_getW(self.skillBg2)/2,G_getH(self.skillBg2)-160), getlocal("warTale_lb1"), G_getLS(20, 18), {anchorCcp = ccp(0.5, 1),childNum=2,fColor=G_ColorBlack})
    end

    G_addLb(self.skillBg2, ccp(G_getW(self.skillBg2)/2,G_getH(self.skillBg2)-16), topLbStr, G_getLS(22, 18), {anchorCcp = ccp(0.5, 0.5),childNum=2})

    local lbViewX = 15
    local desTv = G_addLabelView(self.skillBg2, self.layerNum, ccp(lbViewX, 5), CCSizeMake(G_getW(self.skillBg2)-lbViewX*2, 180), getlocal("warTale_skillDesc_"..self.dataTb.skill,warTaleVoApi:getSkillDescParam(self.dataTb.skill,level)), {fontsize=G_getLS(20, 18), fColor=G_ColorBlack, childNum=3, verticalTextAlignment=kCCVerticalTextAlignmentTop, lbType="left"})
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-9)
    desTv:setMaxDisToBottomOrTop(20)
end