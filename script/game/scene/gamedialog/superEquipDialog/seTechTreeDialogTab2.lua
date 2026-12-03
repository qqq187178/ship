-- 超级装备 科技树第二页（技能）
seTechTreeDialogTab2={}

function seTechTreeDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.tv = nil
	nc.tvNum = 0

    nc.cellWidth = G_VisibleSizeWidth-50
    nc.normalHeight = 155
    -- nc.expandIdx = {}
    -- nc.expandHeight = G_getLS(350,450)

    nc.selectId = {}

	return nc
end

function seTechTreeDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initTableView()

    local btnScale = 0.85
    local function resetHandler()
        PlayEffect(audioCfg.mouseClick)
        if redEquipVoApi:checkHasSkillUnlock()==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("seTechTree_skillNoReset"),28)
            do return end
        end
        if redEquipVoApi:checkHasSkillUnlock()==true then
            local hasEquiped = false
            for k=1,self.tvNum do
                if redEquipVoApi:checkTreeSkillEquiped(k)==true then
                    hasEquiped = true
                    do break end
                end
            end
            if hasEquiped==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("seTechTree_skillReset_prompt1"),28)
                do return end
            end
        end
        local useGems = 0
        local costTmp = {}
        local hasNum = bagVoApi:getItemNumId(self.resetPropData.id)
        if hasNum<self.resetPropData.num then
            useGems = bagVoApi:getPropGemCost(self.resetPropData.key)*(self.resetPropData.num-hasNum)
            costTmp[self.resetPropData.key] = hasNum
        else
            costTmp[self.resetPropData.key] = self.resetPropData.num
        end
        local function resetCallBack(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                for k,v in pairs(costTmp) do
                    bagVoApi:useItemNumId(tonumber(RemoveFirstChar(k)),v)
                end
                if self.propCostNumLb then
                    local newNum = bagVoApi:getItemNumId(self.resetPropData.id)
                    self.propCostNumLb:setString("x"..FormatNumber(newNum))
                
                end
                if useGems > 0 then
                    playerVoApi:setGems(playerVoApi:getGems() - useGems)
                end
                self:initTableView()
            end
        end
        local function confirm()
            socketHelper:redEquipTechSkillReset(resetCallBack,useGems)
        end
        local function confirm12()
            if useGems>0 then
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("seTechTree_no_prop",{useGems}),nil,self.layerNum+1)
            else
                confirm()
            end
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm12,getlocal("dialog_title_prompt"),getlocal("seTechTree_skillReset_prompt"),nil,self.layerNum+1)
    end

    local resetItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",resetHandler,nil,getlocal("dailyTaskReset"),27)
    resetItem:setAnchorPoint(ccp(0.5,0.5))
    resetItem:setScale(btnScale)
    resetItem:setPosition(G_VisibleSizeWidth/4,60)

    local function saveHandler()
        PlayEffect(audioCfg.mouseClick)
        local function saveCallBack()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            self:initTableView()
        end
        self:formatSelectId()
        if SizeOfTable(self.selectId)<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("task_tab3_fb_lab9"),28)
            do return end
        end
        redEquipVoApi:saveTreeSkill(saveCallBack,self.selectId)
    end
    local saveItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",saveHandler,nil,getlocal("collect_border_save"),27)
    saveItem:setAnchorPoint(ccp(0.5,0.5))
    saveItem:setScale(btnScale)
    saveItem:setPosition(ccp(G_VisibleSizeWidth*3/4,60))

    local btnMenu=CCMenu:createWithItem(resetItem)
    btnMenu:addChild(saveItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    btnMenu:setPosition(ccp(0,0))
    self.bgLayer:addChild(btnMenu)

    self.resetPropData = equipTreeCfg.main.resetItem
    self.resetPropData = FormatItem(self.resetPropData)
    self.resetPropData = self.resetPropData[1]
    local propCostIcon = G_getItemIcon(self.resetPropData,50,false,self.layerNum+1,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
    propCostIcon:setAnchorPoint(ccp(1,0.5))
    propCostIcon:setPosition(resetItem:getPositionX()-10,resetItem:getPositionY()+resetItem:getContentSize().height/2*btnScale+25)
    self.bgLayer:addChild(propCostIcon)

    
    local hasNum = bagVoApi:getItemNumId(self.resetPropData.id)
    self.propCostNumLb = GetTTFLabel("x"..FormatNumber(hasNum),G_t5)
    self.propCostNumLb:setAnchorPoint(ccp(0,0.5))
    self.propCostNumLb:setPosition(propCostIcon:getPositionX(),propCostIcon:getPositionY())
    self.bgLayer:addChild(self.propCostNumLb)
    
    if hasNum<self.resetPropData.num then
        self.propCostNumLb:setColor(G_ColorRedFlower)
    end

	return self.bgLayer
end

function seTechTreeDialogTab2:formatSelectId()
    local tmp = {}
    for k,v in pairs(self.selectId) do
        if redEquipVoApi:checkSkillCanSelect(k,v)==false then
            tmp[k] = true
        end
    end
    for k,v in pairs(tmp) do
        self.selectId[k] = nil
    end
end

function seTechTreeDialogTab2:initTableView()

	if self.tv==nil then

        self.tvNum = SizeOfTable(equipTreeCfg.unlock)

        local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_detail_bg.png",CCRect(25, 25, 5, 5),function()end)
        tvBg:setContentSize(CCSize(self.cellWidth,G_VisibleSizeHeight-165-155-10))
        tvBg:setAnchorPoint(ccp(0,0))
        tvBg:setPosition(25,160)
        tvBg:setOpacity(0)
        self.bgLayer:addChild(tvBg)

		local function tvCallBack(...)
		   	return self:eventHandler(...)
		end
		local hd=LuaEventHandler:createHandler(tvCallBack)
		self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvBg:getContentSize().width,tvBg:getContentSize().height),nil)
		self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
		self.tv:setPosition(0,0)
		tvBg:addChild(self.tv)
		self.tv:setMaxDisToBottomOrTop(80)
	else
        -- self.expandIdx = {}
        self.selectId = {}

        self.tv:reloadData()

        if self.propCostNumLb then
            if bagVoApi:getItemNumId(self.resetPropData.id)<self.resetPropData.num then
                self.propCostNumLb:setColor(G_ColorRedFlower)
            end
        end
	end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function seTechTreeDialogTab2:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tvNum+4
	elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.cellWidth,self.normalHeight)
        -- if self.expandIdx["k"..idx]~=nil then
        --     tmpSize=CCSizeMake(self.cellWidth,self.expandHeight)
        -- else
            -- tmpSize=CCSizeMake(self.cellWidth,self.normalHeight)
        -- end
        return tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
        
		if idx<self.tvNum then
            self:loadCCTableViewCell(cell,idx)
        end
		return cell
	elseif fn=="ccTouchBegan" then
	   	return true
   	elseif fn=="ccTouchMoved" then
   	elseif fn=="ccTouchEnded"  then
   	end
end

function seTechTreeDialogTab2:loadCCTableViewCell(cell,idx)
	local class = idx+1
	local skillCfg = redEquipVoApi:getTreeSkillCfg(class)

	local cellWidth = self.cellWidth
    local cellHeight = self.normalHeight
    -- local expanded=false
    -- if self.expandIdx["k"..idx]==nil then
    --     expanded=false
    -- else
    --     expanded=true
    -- end
    -- if expanded then
    --     cellHeight = self.expandHeight
    -- else
        -- cellHeight = self.normalHeight
    -- end
    cell:setContentSize(CCSizeMake(cellWidth,cellHeight))

	local function clickBgHandler(hd,fn,idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("alienArms_cellbg1.png",CCRect(310, 15, 5, 5),clickBgHandler)
    backSprie:setContentSize(CCSizeMake(cellWidth,150))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setTag(1000+idx)
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:setPosition(cellWidth/2,cellHeight-3)
    cell:addChild(backSprie,1)

    local bgWidth = backSprie:getContentSize().width
    local bgHeight = backSprie:getContentSize().height

    local iconBgSp = CCSprite:createWithSpriteFrameName("equipTree_iconBg3.png")
    iconBgSp:setAnchorPoint(ccp(0,0.5))
    iconBgSp:setPosition(ccp(20,bgHeight/2))
    backSprie:addChild(iconBgSp)

    local iconScale = 0.8
    local iconPicName = "equipTree_icon"..class..".png"
	if redEquipVoApi:checkClassUnlock(class)==false then
		iconPicName = "seMaster_lock.png"
		iconScale = 1
	end
	local iconSp = CCSprite:createWithSpriteFrameName(iconPicName)
	iconSp:setAnchorPoint(ccp(0.5,0.5))
	iconSp:setPosition(getCenterPoint(iconBgSp))
	iconSp:setScale(iconScale)
    iconBgSp:addChild(iconSp)

    local posX = iconBgSp:getPositionX()+iconBgSp:getContentSize().width+15
    local classNameLb = GetTTFLabelWrap(redEquipVoApi:getTreeName(class),G_t5,CCSizeMake(self.cellWidth-200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    classNameLb:setAnchorPoint(ccp(0,1))
    classNameLb:setPosition(posX,bgHeight-12)
    backSprie:addChild(classNameLb)

    local selectSp = CCSprite:createWithSpriteFrameName("equipTree_skillSelect.png")
	selectSp:setAnchorPoint(ccp(0.5,0.5))
    selectSp:setPosition(posX+45,8+45)
    selectSp:setVisible(false)
    backSprie:addChild(selectSp,2)

    -- local symbolSp = CCSprite:createWithSpriteFrameName("equipTree_symbol.png")
    -- symbolSp:setAnchorPoint(ccp(0.5,0))
    -- symbolSp:setPosition(posX+45,0)
    -- symbolSp:setVisible(false)
    -- backSprie:addChild(symbolSp,2)

    local function clickHandler(param1,param2,tag)
        if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==true then
            do return end
        end
        PlayEffect(audioCfg.mouseClick)
    	tag = tag - 100
        if self.selectId[class]~=tag then
            self.selectId[class] = tag
            -- symbolSp:setPositionX(posX+110*(self.selectId[class]-1)+45)
            -- symbolSp:setVisible(true)
            local canSelect = redEquipVoApi:checkSkillCanSelect(class,tag)
            if canSelect==true then
                selectSp:setPositionX(posX+110*(self.selectId[class]-1)+45)
            end
            -- self:cellClick(1000+idx,tag,cell)
            if canSelect==true then
                selectSp:setVisible(true)
            end
        -- else
            -- self.selectId[class] = nil
            -- self:cellClick(1000+idx)
        end
        local td=smallDialog:new()
        local tabStr = {" ",redEquipVoApi:getTreeSkillName(class,tag)," ",redEquipVoApi:getTreeSkillDesc(class,tag)," "}
        local tabColor = {G_ColorWhite,G_subTitleColor,G_ColorWhite,G_ColorWhite,G_ColorWhite}
        if redEquipVoApi:checkTreeSkillUnlock(class,tag)==false then
            local unlockStrTb = redEquipVoApi:getTreeSkillUnlockStr(class,tag)
            for k,v in pairs(unlockStrTb) do

                table.insert(tabStr,v)

                if redEquipVoApi:checkSingleSkillUnlock(class,tag,k)==true then
                    table.insert(tabColor,G_ColorEquipGreen)
                else
                    table.insert(tabColor,G_ColorRedFlower)
                end
            end
        end
        tabStr = G_reverseTable(tabStr)
        tabColor = G_reverseTable(tabColor)
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5,tabColor)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    local num = 0
    for skillId,cfg in pairs(skillCfg) do

    	local bgPic = "equipTree_skillBg1.png"
        local iconPic = cfg.icon
        local iconScale = 0.6
        -- if self.selectId[class]==skillId then
        --     symbolSp:setVisible(true)
        --     symbolSp:setPositionX(posX+110*(self.selectId[class]-1)+45)
        -- end
    	if redEquipVoApi:checkSkillHasEquiped(class,skillId)==true then
    		bgPic = "equipTree_skillBg2.png"
        else
            if self.selectId[class]==skillId and redEquipVoApi:checkSkillCanSelect(class,skillId)==true then
                selectSp:setVisible(true)
                selectSp:setPositionX(posX+110*(self.selectId[class]-1)+45)
            end
        end

        local skillIconBgSp = LuaCCSprite:createWithSpriteFrameName(bgPic,clickHandler)
        skillIconBgSp:setAnchorPoint(ccp(0,0))
        skillIconBgSp:setPosition(ccp(posX+110*num,8))
        skillIconBgSp:setTag(100+num+1)
        skillIconBgSp:setTouchPriority(-(self.layerNum-1)*20-3)
        backSprie:addChild(skillIconBgSp,1)

	    local skillIconSp = nil
        if redEquipVoApi:checkTreeSkillUnlock(class,skillId)==false then
            skillIconSp = GraySprite:createWithSpriteFrameName(iconPic)
        else 
            skillIconSp = CCSprite:createWithSpriteFrameName(iconPic)
        end
    	skillIconSp:setAnchorPoint(ccp(0.5,0.5))
    	skillIconSp:setPosition(getCenterPoint(skillIconBgSp))
    	skillIconSp:setScale(iconScale)
	    skillIconBgSp:addChild(skillIconSp,1)

	    num = num + 1
    end

    -- if expanded==true then --显示展开信息
    --     local function touchHander()
    --     end
    --     local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("equipTree_exBg.png",CCRect(49, 45, 1, 1),function()end)
    --     exBg:setContentSize(CCSize(cellWidth-16,cell:getContentSize().height-backSprie:getContentSize().height-12))
    --     exBg:setAnchorPoint(ccp(0.5,1))
    --     exBg:setPosition(ccp(cellWidth/2,backSprie:getPositionY()-backSprie:getContentSize().height-2))
    --     exBg:setTag(2)
    --     cell:addChild(exBg)

    --     self:exbgCell(exBg,idx)
    -- end
end

-- function seTechTreeDialogTab2:exbgCell(exBg,idx)
-- 	if exBg==nil then
-- 		do return end
-- 	end

-- 	local class = idx + 1

--     local bgWidth = exBg:getContentSize().width
--     local bgHeight = exBg:getContentSize().height

--     local skillId = self.selectId[class]

--     local posX = 25
--     local posY = bgHeight - G_getLS(25,15)
--     local skillNameLb = GetTTFLabelWrap(redEquipVoApi:getTreeSkillName(class,skillId),G_t4,CCSizeMake(bgWidth-posX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
--     skillNameLb:setAnchorPoint(ccp(0,1))
--     skillNameLb:setPosition(25,posY)
--     exBg:addChild(skillNameLb)

--     posY = posY - skillNameLb:getContentSize().height - 10

--     local skillDescLb = GetTTFLabelWrap(redEquipVoApi:getTreeSkillDesc(class,skillId),G_t5,CCSizeMake(bgWidth-posX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
--     skillDescLb:setAnchorPoint(ccp(0,1))
--     skillDescLb:setPosition(25,posY)
--     exBg:addChild(skillDescLb)

--     posY = posY - skillDescLb:getContentSize().height - 10

--     -- 如果技能未解锁，显示解锁条件
--     if redEquipVoApi:checkTreeSkillUnlock(class,skillId)==false then
--         local unlockStrTb = redEquipVoApi:getTreeSkillUnlockStr(class,skillId)
--         for k,v in pairs(unlockStrTb) do
--             local unlockStrLb = GetTTFLabelWrap(v,G_t5,CCSizeMake(bgWidth-posX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
--             unlockStrLb:setAnchorPoint(ccp(0,1))
--             unlockStrLb:setPosition(25,posY)
--             if redEquipVoApi:checkSingleSkillUnlock(class,skillId,k)==true then
--                 unlockStrLb:setColor(G_ColorEquipGreen)
--             else
--                 unlockStrLb:setColor(G_ColorRedFlower)
--             end
--             exBg:addChild(unlockStrLb)
--             posY = posY - unlockStrLb:getContentSize().height - 5
--         end
--     end
-- end

--点击了cell或cell上某个按钮
-- function seTechTreeDialogTab2:cellClick(idx,skillId,cell)
--     if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
--         PlayEffect(audioCfg.mouseClick)
--         if self.expandIdx["k"..(idx-1000)]==nil then
--             if skillId~=nil then
--                 self.expandIdx["k"..(idx-1000)]=idx-1000
--                 self.tv:openByCellIndex(idx-1000,self.normalHeight)
--             end
--         else
--             if skillId==nil then
--                 self.expandIdx["k"..(idx-1000)]=nil
--                 self.tv:closeByCellIndex(idx-1000,self.expandHeight)
--             end
--             if cell then
--                 local exBg = tolua.cast(cell:getChildByTag(2),"CCSprite")
--                 self:exbgCell(exBg,idx-1000)
--             end
--         end
--     end
-- end

function seTechTreeDialogTab2:dispose()
	
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self.tv = nil
	self.tvNum = nil

    self.cellWidth = nil
    self.cellHeight = nil

	self = nil
end
