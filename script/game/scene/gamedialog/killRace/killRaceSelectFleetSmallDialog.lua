-- 夺海奇兵 选择舰队小面板
killRaceSelectFleetSmallDialog=smallDialog:new()

function killRaceSelectFleetSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	require "luascript/script/config/gameconfig/relativeCfg"
	return nc
end

-- posIdx: 布阵位置几号位
function killRaceSelectFleetSmallDialog:init(layerNum,parentCallBack,posIdx)
	self.isTouch=nil
	self.isUseAmi = true
	self.layerNum=layerNum
	self.bgSize=CCSizeMake(600,G_VisibleSizeHeight-300)

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_small_dialog_bg.png",CCRect(280, 84, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.dialogLayer:addChild(self.bgLayer,2)

    -- 非面板区域的阴影
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(220)
    self.dialogLayer:addChild(touchDialogBg,1)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setAnchorPoint(ccp(0.5,0))
    topForbidSp:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-50))
    topForbidSp:setTouchPriority(-(layerNum-1)*20-6)
    topForbidSp:setVisible(false)
    dialogBg:addChild(topForbidSp,1)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setAnchorPoint(ccp(0.5,1))
    bottomForbidSp:setPosition(ccp(self.bgSize.width/2,105))
    bottomForbidSp:setTouchPriority(-(layerNum-1)*20-6)
    bottomForbidSp:setVisible(false)
    dialogBg:addChild(bottomForbidSp,1)

	-- 内容
	self:initContent(parentCallBack,posIdx)

	self:show()

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
end

function killRaceSelectFleetSmallDialog:initContent(parentCallBack,posIdx)

	-- 背景
	local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_detail_bg.png",CCRect(25, 25, 5, 5),function()end)
    backSprie:setContentSize(CCSize(self.bgSize.width-40,self.bgSize.height-55-110))
   	backSprie:setAnchorPoint(ccp(0,0))
   	backSprie:setPosition(ccp(20,110))
    self.bgLayer:addChild(backSprie)
		
    local bgWidth = backSprie:getContentSize().width
    local bgHeight = backSprie:getContentSize().height

    local fontSize = 24
	if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
		fontSize = 22
	end

	-- 标题
    local titleLb = GetTTFLabelWrap(getlocal("choiceFleet"),fontSize,CCSizeMake(280,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-23))
    self.bgLayer:addChild(titleLb)

	-- 每组船的数量 
	local troopNum = killRaceCfg.troopsNum
	-- 当前兵池
	local fleetTb = killRaceVoApi:getCanUseTroopPool()
	-- 获取推荐的克制舰船
	killRaceVoApi:getGoodFleet(posIdx,fleetTb)
	-- 兵池所有舰船数量
	local fleetNumTb = {}
	for k,v in pairs(fleetTb) do
		fleetNumTb[v[1]] = v[2]
	end
	-- 兵池所有舰队种类数
    local cellNum=SizeOfTable(fleetTb)
    -- 一行摆放三个，需要多少行
    cellNum=math.ceil(cellNum/3)
	local tableView = nil
	-- 当前选中的舰船
	local selectFleetSp = nil
	-- 当前选中的tag
	local selectFleetTag = nil
   	local cellHeight = 220
	local function callBack(handler,fn,idx,cel)
       	if fn=="numberOfCellsInTableView" then
			return 1
   		elseif fn=="tableCellSizeForIndex" then
       		local tmpSize
       		tmpSize=CCSizeMake(bgWidth,cellHeight*cellNum)
       		return tmpSize
   		elseif fn=="tableCellAtIndex" then
			local cell=CCTableViewCell:new()
			cell:autorelease()

			if fleetTb~=nil then

				local numX=0
				local numY=0
				-- 选中的效果-边框
				local selectBorderSp
				-- 选中的效果-数量
				local soldiersSelectedLbNum
				-- 选中的效果-数量背景
				local selectedBgSp
				if numX==0 and numY==0 then
					-- 选中的效果-边框
					selectBorderSp=CCSprite:createWithSpriteFrameName("TeamTankSelected.png")
					selectBorderSp:setScale(145/selectBorderSp:getContentSize().width)
					cell:addChild(selectBorderSp,3)
					-- 选中的效果-数量
					soldiersSelectedLbNum = GetTTFLabel(" ",24)
					cell:addChild(soldiersSelectedLbNum,4)
					-- 选中的效果-数量背景
					selectedBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBgSelected.png",CCRect(15, 15, 1, 1),function()end)
				   	selectedBgSp:setContentSize(CCSizeMake(80,36))
				   	selectedBgSp:setScale(0.9)
					cell:addChild(selectedBgSp,3)

					if selectFleetTag==nil then
						selectBorderSp:setPosition(ccp(0,-99999))
						soldiersSelectedLbNum:setPosition(ccp(0,-99999))
						selectedBgSp:setPosition(ccp(0,-99999))
					end
           		end

				-- 点击舰船，如果数量不足一组，则弹出补兵界面，否则直接上阵
		   		local function touch(object,name,tag)
		        	if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==false then
		            PlayEffect(audioCfg.mouseClick)
		            	-- 此船总数量
						local fleetNum = fleetNumTb[tag]
						if fleetNum<troopNum then
							local function buyFleetHandler()
								fleetNumTb[tag] = fleetNumTb[tag] + troopNum
								for k,v in pairs(fleetTb) do
									if v[1]==tag then
										fleetTb[k][2] = fleetTb[k][2] + troopNum
										do break end
									end
								end
								selectFleetTag = tag
								if tableView then
									local recordPoint = tableView:getRecordPoint()
									tableView:reloadData()
									tableView:recoverToRecordPoint(recordPoint)
								end
							end
							if killRaceVoApi:checkAutoExchange()==true then
								-- 兑换所需的舰队
								local needNum = killRaceVoApi:getTroopExchangeCostNum(1)
								if tankVoApi:getTankCountByItemId(tag)<needNum then
									smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_troop_buy_not_enough",{getlocal(tankCfg[tag].name)}),30)
								else
									local fleetExchangeTb = {}
								    table.insert(fleetExchangeTb,{"a"..tag,needNum})
								    local function requestCallBack()
								    	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("killRace_troop_buy_ok",{killRaceCfg.troopsNum,getlocal(tankCfg[tag].name),needNum}),30)
								    	buyFleetHandler()
								    end
								    killRaceVoApi:requestTroopExchange(requestCallBack,fleetExchangeTb)
								end
							else
								killRaceVoApi:showTroopExchangeSmallDialog(self.layerNum+1,tag,buyFleetHandler)
				        	end
				        else
				        	-- 将所有舰队的数量都回归拥有值
				            for k,v in pairs(fleetTb) do
				                local spriteL=cell:getChildByTag(v[1])
				                local lb=spriteL:getChildByTag(2)
				                lb=tolua.cast(lb,"CCLabelTTF")
				                lb:setString(v[2])
				            end
				            -- 找到舰队精灵
				            local touchSp=cell:getChildByTag(tag)
				            selectFleetSp=touchSp
				            selectBorderSp:setPosition(touchSp:getPosition())
				            -- 找到舰队数量lable
				            local soldiersLbNum=touchSp:getChildByTag(2)
				            soldiersLbNum=tolua.cast(soldiersLbNum,"CCLabelTTF")
				            local soldierCount=fleetNum-troopNum
				            -- 设置剩余数量
				            soldiersLbNum:setString(soldierCount)
				            -- 设置选中效果
				            soldiersSelectedLbNum:setString(troopNum)
				            soldiersSelectedLbNum:setPosition(ccp(touchSp:getPositionX(),touchSp:getPositionY()-45))
				        	selectedBgSp:setPosition(ccp(touchSp:getPositionX(),touchSp:getPositionY()-45))
				        end
			        end
		        end
       		
           		for k,v in pairs(fleetTb) do
               		local tankId = v[1]
					local sprite = LuaCCSprite:createWithSpriteFrameName(tankCfg[tankId].icon,touch)
					sprite:setAnchorPoint(ccp(0.5,0.5))
					sprite:setTag(tankId)
					sprite:setIsSallow(true)
					sprite:setTouchPriority((-(self.layerNum-1)*20-3))
					local wid = 130 
					local spriteScale = wid/sprite:getContentSize().width
					sprite:setPosition(20+wid/2+wid*numX+45*numX,cellHeight*cellNum+30-cellHeight/2-numY*cellHeight)
					sprite:setScale(spriteScale)
					cell:addChild(sprite,2)

					local soldiersLbName = GetTTFLabelWrap(getlocal(tankCfg[tankId].name),fontSize,CCSizeMake(130,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
					soldiersLbName:setAnchorPoint(ccp(0.5,1))
					soldiersLbName:setPosition(ccp(sprite:getContentSize().width/2,-37))
					soldiersLbName:setScale(1/spriteScale)
					sprite:addChild(soldiersLbName,2)

					local numSprie =LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg.png",CCRect(15, 15, 1, 1),function()end)
					numSprie:setContentSize(CCSizeMake(130,36))
					numSprie:setAnchorPoint(ccp(0.5,0.5))
					numSprie:setPosition(ccp(sprite:getContentSize().width/2,-18))
					numSprie:setScale(1/spriteScale)
					sprite:addChild(numSprie,1)

	               	local soldiersLbNum = GetTTFLabel(v[2],26)
	                soldiersLbNum:setAnchorPoint(ccp(0.5,0.5))
	                soldiersLbNum:setPosition(ccp(sprite:getContentSize().width/2,-18))
	                soldiersLbNum:setScale(1/spriteScale)
	                soldiersLbNum:setTag(2)
	                sprite:addChild(soldiersLbNum,2)
	                -- 不足一组船数量为红色
	                if v[2]<killRaceCfg.troopsNum then
	                	soldiersLbNum:setColor(G_ColorRed)

	                	local addSp=CCSprite:createWithSpriteFrameName("killRace_troop_add.png")
						addSp:setPosition(ccp(sprite:getContentSize().width-addSp:getContentSize().width/2-5,addSp:getContentSize().height/2+5))
						addSp:setOpacity(200)
						sprite:addChild(addSp,1)
	                end

					local function showInfoHandler(hd,fn,idx)
	                    if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==false then
	                        if G_checkClickEnable()==false then
	                            do return end
	                        else
	                            base.setWaitTime=G_getCurDeviceMillTime()
	                        end
	                        PlayEffect(audioCfg.mouseClick)
	                        require "luascript/script/game/scene/gamedialog/killRace/killRaceFleetInfoDialog"
	                        killRaceFleetInfoDialog:create(nil,tankId,self.layerNum+1,true)
	                    end
	                end
	                local tipItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfoHandler,nil,nil,nil)
	                local spScale=0.75/spriteScale
	                tipItem:setScale(spScale)
	                local tipMenu = CCMenu:createWithItem(tipItem)
	                tipMenu:setPosition(ccp(tipItem:getContentSize().width/2*spScale-3,sprite:getContentSize().height-tipItem:getContentSize().width/2*spScale))
	                tipMenu:setTouchPriority(-(self.layerNum-1)*20-4)
	                sprite:addChild(tipMenu,5)

	                -- 如果刷新之前已经存储选中tag，那么刷新之后选中tag的舰船
	                if selectFleetTag and tankId==selectFleetTag then
	                	-- 舰队精灵
			            selectFleetSp=sprite
			            selectBorderSp:setPosition(sprite:getPosition())
			            -- 舰队数量lable
			            local soldierCount=v[2]-troopNum
			            -- 设置剩余数量
			            soldiersLbNum:setString(soldierCount)
			            -- 设置选中效果
			            soldiersSelectedLbNum:setString(troopNum)
			            soldiersSelectedLbNum:setPosition(ccp(sprite:getPositionX(),sprite:getPositionY()-45))
			        	selectedBgSp:setPosition(ccp(sprite:getPositionX(),sprite:getPositionY()-45))
	                
			        	selectFleetTag = nil
	                end

	                -- 标记推荐
	                if v[3]==true then
	                	-- 推荐舰队
	                	local goodFleetSp = CCSprite:createWithSpriteFrameName("killRace_good_fleet.png")
	                	goodFleetSp:setAnchorPoint(ccp(1,1))
	                	goodFleetSp:setPosition(ccp(sprite:getContentSize().width+2,sprite:getContentSize().height+2))
	                	goodFleetSp:setScale(1/spriteScale)
	                	sprite:addChild(goodFleetSp,5)
	                end

	               	numX=numX+1
	               	if numX>2 then
						numX=0
						numY=numY+1
	               	end
            	end
       		end

			return cell
		elseif fn=="ccTouchBegan" then
			self.isMoved=false
			return true
		elseif fn=="ccTouchMoved" then
			self.isMoved=true
		elseif fn=="ccTouchEnded"  then
		end
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(bgWidth,bgHeight),nil)
    tableView:setTableViewTouchPriority((-(self.layerNum-1)*20-5))
    tableView:setPosition(ccp(0,0))
    tableView:setMaxDisToBottomOrTop(120)
    backSprie:addChild(tableView)

    --确定
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)    
        if selectFleetSp==nil then
            self:close()
            do return end
        end
        local id=selectFleetSp:getTag()
        parentCallBack(id,troopNum)
        self:close()
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,2,getlocal("ok"),25)
    sureItem:setPosition(ccp(self.bgSize.width/2,60))
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(0,0))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(sureMenu)
end

function killRaceSelectFleetSmallDialog:dispose()



end







