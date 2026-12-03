-- 精英战舰 战舰分类星级展示
eliteShipStarDialogTab={}

function eliteShipStarDialogTab:new(showFleetGroup)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.showFleetGroup = showFleetGroup

	return nc
end

function eliteShipStarDialogTab:init(layerNum,parent,fleetType)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

    self.fleetType = fleetType

	self:initTableView()

    local function refreshListener(event,data)
        if self.bgLayer~=nil then
            if data then
                for k,v in pairs(data) do
                    if v==fleetType then
                        self:initTableView()
                        do return end
                    end
                end
            end
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("eliteShip.ship.refresh",refreshListener)

	return self.bgLayer
end

function eliteShipStarDialogTab:initTableView()

    self.groupTvList = {}

	if self.tv==nil then

        self.fleetGroupTb = eliteShipVoApi:getShipTypeGroupTb(self.fleetType)
        self.tvNum = #self.fleetGroupTb

        self.bigCellSize = CCSizeMake(G_VisibleSizeWidth - 50,234)
        self.smallCellSize = CCSizeMake(150,135)

        local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_detail_bg.png",CCRect(25, 25, 5, 5),function()end)
        tvBg:setContentSize(CCSize(self.bigCellSize.width,G_VisibleSizeHeight-345))
        tvBg:setAnchorPoint(ccp(0,0))
        tvBg:setPosition(25,30)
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
		local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
	end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function eliteShipStarDialogTab:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return self.tvNum
	elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.bigCellSize.width,self.bigCellSize.height)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

        self:loadCCTableViewCell(cell,idx)

		return cell
	elseif fn=="ccTouchBegan" then
	   	return true
   	elseif fn=="ccTouchMoved" then
   	elseif fn=="ccTouchEnded"  then
   	end
end

-- --创建或刷新CCTableViewCell
function eliteShipStarDialogTab:loadCCTableViewCell(parent,parentIdx)

    local backSprie = CCSprite:createWithSpriteFrameName("eliteShip_groupBg.png")
    backSprie:setAnchorPoint(ccp(0.5,0.5))
    backSprie:setPosition(self.bigCellSize.width/2,self.bigCellSize.height/2)
    parent:addChild(backSprie)

    local fleetGroup = self.fleetGroupTb[parentIdx+1]
    local fleetList = eliteShipVoApi:getShipListByGroup(self.fleetType,fleetGroup)
    local function sortByIdx(a,b)
        local aCfg = G_getFleetCfgByKey(a.key)
        local bCfg = G_getFleetCfgByKey(b.key)
        local aSortId = tonumber(aCfg.sortId or 0)
        local bSortId = tonumber(bCfg.sortId or 0)
        return aSortId>bSortId
    end
    table.sort(fleetList,sortByIdx)
    local groupNum = #fleetList

    local titleLb = GetTTFLabelWrap(getlocal("eliteShip_group_"..fleetGroup).." "..G_LV()..eliteShipVoApi:getGroupLevel(fleetGroup),G_getLS(22,16),CCSizeMake(210-G_getLS(25,15),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(G_getLS(25,15),backSprie:getContentSize().height-17)
    backSprie:addChild(titleLb)

    local function selectShillHandler()
        if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if eliteShipVoApi:checkGroupCanEquipSkill(fleetGroup)==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("eliteShip_prompt5"),28)
                do return end
            end
            local function closeCallBack(needRefreshGroup)
                local tmp = {}
                table.insert(tmp,self.fleetType)
                if needRefreshGroup and needRefreshGroup~=self.fleetType then
                    table.insert(tmp,needRefreshGroup)
                end
                eventDispatcher:dispatchEvent("eliteShip.ship.refresh",tmp)
            end
            eliteShipVoApi:showSelectSkillSmallDialog(self.layerNum+1,closeCallBack,fleetGroup)
        end
    end
    local skillBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(5, 5, 2, 2),selectShillHandler)
    skillBgSp:setContentSize(CCSizeMake(backSprie:getContentSize().width-50,65))
    skillBgSp:setAnchorPoint(ccp(0,0))
    skillBgSp:setPosition(25,0)
    skillBgSp:setTouchPriority(-(self.layerNum-1)*20-3)
    skillBgSp:setOpacity(0)
    backSprie:addChild(skillBgSp)

    local equipSkill = eliteShipVoApi:getGroupEquipSkillKey(fleetGroup)
    local skillSelectSp = CCSprite:createWithSpriteFrameName(equipSkill==nil and "eliteShip_addBtn.png" or "eliteShip_replace1.png")
    skillSelectSp:setAnchorPoint(ccp(0,0.5))
    skillSelectSp:setPosition(0,skillBgSp:getContentSize().height/2-3)
    skillBgSp:addChild(skillSelectSp)

    local skillNameLb = GetTTFLabelWrap(eliteShipVoApi:getGroupEquipSkillName(fleetGroup),G_getLS(22,16),CCSizeMake(skillBgSp:getContentSize().width-(skillSelectSp:getContentSize().width+25),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    skillNameLb:setAnchorPoint(ccp(0,0.5))
    skillNameLb:setPosition(skillSelectSp:getPositionX()+skillSelectSp:getContentSize().width+15,skillSelectSp:getPositionY())
    skillBgSp:addChild(skillNameLb)

    local groupTv = nil
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return groupNum
        elseif fn=="tableCellSizeForIndex" then
            return self.smallCellSize
        elseif fn=="tableCellAtIndex" then

            local cell = CCTableViewCell:new()
            cell:autorelease()

            local cellData  = fleetList[idx+1]

            local function clickIcon()
                local tmpTv = self.groupTvList[fleetGroup]
                if tmpTv and tmpTv:getScrollEnable()==true and tmpTv:getIsScrolled()==false then
                    local function closeCallBack(flag)
                        if flag==true then
                            local tmpTv2 = self.groupTvList[fleetGroup]
                            if tmpTv2 then
                                local recordPoint=tmpTv2:getRecordPoint()
                                tmpTv2:reloadData()
                                tmpTv2:recoverToRecordPoint(recordPoint)
                            end
                        end
                    end
                    eliteShipVoApi:showSkillRiseSmallDialog(self.layerNum+1,self,cellData.key,closeCallBack)
                end
            end
            local iconSp = tankVoApi:getFleetPicSp(cellData.key,clickIcon,4,true,nil,nil,-5)
            iconSp:setAnchorPoint(ccp(0,0.5))
            iconSp:setPosition(20,self.smallCellSize.height/2)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
            iconSp:setScale(110/iconSp:getContentSize().height)
            cell:addChild(iconSp)

            local skillBgPic,skillIconPic,eliteSkillStr,skillStrColor,equipSkillFlag = eliteShipVoApi:getFleetSkillSmallIconInfo(cellData.key)
            
            if equipSkillFlag~=2 then
                -- 显示当前战舰装备的精锐技能
                local eliteSkillBg = CCSprite:createWithSpriteFrameName(skillBgPic)
                eliteSkillBg:setAnchorPoint(ccp(0,1))
                eliteSkillBg:setPosition(0,iconSp:getContentSize().height)
                iconSp:addChild(eliteSkillBg)

                if skillIconPic then
                    local eliteSkillIcon = CCSprite:createWithSpriteFrameName(skillIconPic)
                    eliteSkillIcon:setPosition(getCenterPoint(eliteSkillBg))
                    eliteSkillIcon:setScale((eliteSkillBg:getContentSize().height)/eliteSkillIcon:getContentSize().height)
                    eliteSkillBg:addChild(eliteSkillIcon)
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    groupTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(self.bigCellSize.width-10,self.smallCellSize.height),nil)
    groupTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    groupTv:setPosition(5,65)
    groupTv:setMaxDisToBottomOrTop(50)
    backSprie:addChild(groupTv,1)
    
    self.groupTvList[fleetGroup] = groupTv

    -- 需要显示标题闪光动画,闪过之后就清空，以后不需要再闪
    if self.showFleetGroup==fleetGroup then
        self.showFleetGroup = nil

        local lightSp=CCSprite:createWithSpriteFrameName("buy_light_0.png")
        lightSp:setAnchorPoint(ccp(0,1))
        lightSp:setPosition(0,backSprie:getContentSize().height)
        lightSp:setScaleX(285/lightSp:getContentSize().width)
        lightSp:setScaleY(35/lightSp:getContentSize().height)
        backSprie:addChild(lightSp,10)

        local function removeSelf()
            if lightSp then
                lightSp:removeFromParentAndCleanup(true)
                lightSp = nil  
            end
        end

        local spcArr=CCArray:create()
        for kk=0,11 do
            local nameStr="buy_light_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            spcArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(spcArr)
        animation:setDelayPerUnit(0.06)
        local animate=CCAnimate:create(animation)
        local delayAction=CCDelayTime:create(0.1)
        local repeat3=CCRepeat:create(animate,3)
        local removeFunc=CCCallFunc:create(removeSelf)
        local seq=G_getActionSequence({delayAction,repeat3,removeFunc})
        lightSp:runAction(seq)

    end
end

function eliteShipStarDialogTab:dispose()
	
    eventDispatcher:removeEventListener("eliteShip.ship.refresh",self.refreshListener)

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
