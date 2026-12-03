--可授勋将领列表
heroHonorDialogTabSB={}
function heroHonorDialogTabSB:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.heroList=nil
	return nc
end

function heroHonorDialogTabSB:init(layerNum)
	self.layerNum=layerNum
	self.bgLayer=CCLayer:create()
	self.heroList=heroVoApi:getCanHonorHeroList()
	self.curHero=heroVoApi:getCurrentHonorHero()
	local function honorListener(event,data)
		self:dealWithEvent(event,data)
	end
	self.honorListener=honorListener
	eventDispatcher:addEventListener("hero.honor",honorListener)
	self:initTableView()
	self.noHeroLb=GetTTFLabelWrap(getlocal("hero_honor_noCanHonor"),G_t5,CCSizeMake(G_VisibleSizeWidth - 80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	-- self.noHeroLb:setColor(G_ColorGray)
	self.noHeroLb:setPosition(ccp(G_VisibleSizeWidth/2,(G_VisibleSizeHeight - 135)*2/3))
	self.bgLayer:addChild(self.noHeroLb)
	if(#self.heroList==0)then
		self.noHeroLb:setVisible(true)
	else
		self.noHeroLb:setVisible(false)
	end
	return self.bgLayer
end

--设置对话框里的tableView
function heroHonorDialogTabSB:initTableView()
	local function callBack(...)
	   return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 50,G_VisibleSizeHeight - 200),nil)
	self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setPosition(ccp(25,30))
	self.bgLayer:addChild(self.tv)
	self.tv:setMaxDisToBottomOrTop(80)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function heroHonorDialogTabSB:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return #(self.heroList)
	elseif fn=="tableCellSizeForIndex" then
		return CCSizeMake(G_VisibleSizeWidth - 50,160)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local function cellClick(object,fn,tag)
			if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
				if G_checkClickEnable()==false then
	                do
	                    return
	                end
	            else
	                base.setWaitTime=G_getCurDeviceMillTime()
	            end
				local index=tag - 1000
				self:showHonor(index)
			end
		end
		local hero=self.heroList[idx+1]
		local height = 150
		local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),cellClick)
		backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 50, height))
		backSprie:setAnchorPoint(ccp(0,0))
		backSprie:setTag(1001 + idx)
		backSprie:setIsSallow(false)
		backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
		cell:addChild(backSprie,1)

		local mIcon=heroVoApi:getHeroIcon(hero.hid,hero.productOrder)
		mIcon:setPosition(ccp(80,height/2+7))
		backSprie:addChild(mIcon,1)
		mIcon:setScale(0.6)
		local nameStr=getlocal(heroListCfg[hero.hid].heroName)
		if  heroVoApi:isInQueueByHid(hero.hid) then
			nameStr=nameStr..getlocal("designate")
		end
		if(self.curHero and self.curHero.hid==hero.hid)then
			local borderFlame1 = CCParticleSystemQuad:create("worldWar/fireBorder.plist")
			borderFlame1:setScaleX(1.46)
			borderFlame1:setPositionType(kCCPositionTypeGrouped)
			borderFlame1:setPosition(ccp((G_VisibleSizeWidth - 60)/2,0))
			backSprie:addChild(borderFlame1)
			local borderFlame2 = CCParticleSystemQuad:create("worldWar/fireBorder.plist")
			borderFlame2:setScaleX(1.46)
			borderFlame2:setPositionType(kCCPositionTypeGrouped)
			borderFlame2:setPosition(ccp((G_VisibleSizeWidth - 60)/2,height - 5))
			backSprie:addChild(borderFlame2)
			local borderFlame3 = CCParticleSystemQuad:create("worldWar/fireBorderVertical.plist")
			borderFlame3:setScaleY(0.35)
			borderFlame3:setPositionType(kCCPositionTypeGrouped)
			borderFlame3:setPosition(ccp(5,height/2))
			backSprie:addChild(borderFlame3)
			local borderFlame4 = CCParticleSystemQuad:create("worldWar/fireBorderVertical.plist")
			borderFlame4:setScaleY(0.35)
			borderFlame4:setPositionType(kCCPositionTypeGrouped)
			borderFlame4:setPosition(ccp(backSprie:getContentSize().width-5,height/2))
			backSprie:addChild(borderFlame4)
			self.flameTb={borderFlame1,borderFlame2,borderFlame3,borderFlame4}
		end
		local fontSize=G_t11
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw"  then
        	fontSize=20
		end
		local nameLb=GetTTFLabel(nameStr,fontSize)
		local color=heroVoApi:getHeroColor(heroVo.productOrder)
		nameLb:setColor(color)
		nameLb:setAnchorPoint(ccp(0,0.5))
		nameLb:setPosition(ccp(mIcon:getContentSize().width + 10,height - 48))
		backSprie:addChild(nameLb)
		local lvStr=G_LV()..hero.level.."/"..G_LV()..heroCfg.heroLevel[hero.productOrder]
		local lvLb=GetTTFLabel(lvStr,G_t11)
		lvLb:setAnchorPoint(ccp(0,0.5))
		lvLb:setPosition(ccp(mIcon:getContentSize().width + 10,30+17))
		backSprie:addChild(lvLb)

		local function onClickBtn(tag,object)
			if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
				if G_checkClickEnable()==false then
	                do
	                    return
	                end
	            else
	                base.setWaitTime=G_getCurDeviceMillTime()
	            end
				local index=tag - 1000
				self:showHonor(index)
			end
		end
		local menuItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",onClickBtn,1001 + idx,getlocal("alliance_list_check_info"),25)
		menuItem:setAnchorPoint(ccp(1,0.5))
		menuItem:setScale(0.85)
		menuItem:setPosition(backSprie:getContentSize().width-20,height/2)
		local menuBtn=CCMenu:createWithItem(menuItem)
		menuBtn:setTouchPriority(-(self.layerNum-1)*20-2)
		menuBtn:setPosition(0,0)
		backSprie:addChild(menuBtn)
		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

	end
end

function heroHonorDialogTabSB:showHonor(index)
	local hero=self.heroList[index]
	if(hero)then
		heroVoApi:showHonorTaskDialog(hero,self.layerNum + 1)
	end
end

function heroHonorDialogTabSB:dealWithEvent(event,data)
	if(data.type=="accept")then
		self.heroList=heroVoApi:getCanHonorHeroList()
		self.curHero=heroVoApi:getCurrentHonorHero()
		self.tv:reloadData()
	elseif(data.type=="success")then
		self.heroList=heroVoApi:getCanHonorHeroList()
		self.curHero=heroVoApi:getCurrentHonorHero()
		self.tv:reloadData()
		if(#self.heroList==0)then
			self.noHeroLb:setVisible(true)
		else
			self.noHeroLb:setVisible(false)
		end
	elseif(data.type=="cancel")then
		if(self.flameTb)then
			for k,v in pairs(self.flameTb) do
				if(v and v:getParent())then
					v:removeFromParentAndCleanup(true)
				end
			end
			self.flameTb=nil
		end
		self.heroList=heroVoApi:getCanHonorHeroList()
		self.curHero=heroVoApi:getCurrentHonorHero()
		self.tv:reloadData()
	elseif(data.type=="update")then
		self.heroList=heroVoApi:getCanHonorHeroList()
		self.curHero=heroVoApi:getCurrentHonorHero()
		self.tv:reloadData()
	end
end

function heroHonorDialogTabSB:tick()

end

function heroHonorDialogTabSB:dispose()
	eventDispatcher:removeEventListener("hero.honor",self.honorListener)
	self.bgLayer:removeFromParentAndCleanup(true)
	self.layerNum=nil
	self.bgLayer=nil
end