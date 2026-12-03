alienTechDialogTab1={}

function alienTechDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.tv1=nil -- 所有船
	self.tv2=nil -- 一类船的所有树
	self.tv3=nil -- 一类船的所有buff
	self.iconBgTab={}
	self.selectIndex=1
	self.cellWidth=430
	self.normalHeight=135
    self.extendSpTag=113
	self.expandIdx={}
    self.expandHeight=1136-155
    self.lineWidth=20
    self.expandBtnTab = {}
    self.expandIconBgTab={}
    self.buffIconBgTab={}
    self.buffParticleTab={}

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/dimensionalWar/dimensionalWar.plist")
	return nc
end

function alienTechDialogTab1:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initBg()
	self:initTableView1()
	self:initTableView2()
	return self.bgLayer
end

function alienTechDialogTab1:initBg()
	local function click(hd,fn,idx)
	end
	local bgSprie=LuaCCScale9Sprite:createWithSpriteFrameName("alien_tech_content_bg.png",CCRect(20, 20, 10, 10),click)
	bgSprie:setContentSize(CCSizeMake(450, self.bgLayer:getContentSize().height-130))
	bgSprie:setPosition(ccp(158,30))
	bgSprie:ignoreAnchorPointForPosition(false)
	bgSprie:setIsSallow(false)
	bgSprie:setTouchPriority(-(self.layerNum-1)*20-2)
	bgSprie:setAnchorPoint(ccp(0,0))
	self.bgLayer:addChild(bgSprie,1)

	local iScale=1.3
	local upIcon=CCSprite:createWithSpriteFrameName("direct_btn_image.png")
	upIcon:setAnchorPoint(ccp(0.5,0.5))
	upIcon:setPosition(ccp(90,self.bgLayer:getContentSize().height-143))
	upIcon:setScale(iScale)
	self.bgLayer:addChild(upIcon,1)

	local fobidSp1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),click)
	fobidSp1:setContentSize(CCSizeMake(130,90))
	fobidSp1:setAnchorPoint(ccp(0.5,0.5))
	fobidSp1:setPosition(upIcon:getPosition())
	fobidSp1:setOpacity(0)
	fobidSp1:setIsSallow(true)
	fobidSp1:setTouchPriority(-(self.layerNum-1)*20-9)
	self.bgLayer:addChild(fobidSp1,1)

	local downIcon=CCSprite:createWithSpriteFrameName("direct_btn_image.png")
	downIcon:setAnchorPoint(ccp(0.5,0.5))
	downIcon:setPosition(ccp(90,75))
	downIcon:setScale(iScale)
	downIcon:setRotation(180)
	self.bgLayer:addChild(downIcon,1)

	local fobidSp2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),click)
	fobidSp2:setContentSize(CCSizeMake(130,105))
	fobidSp2:setAnchorPoint(ccp(0.5,0.5))
	fobidSp2:setPosition(downIcon:getPosition())
	fobidSp2:setOpacity(0)
	fobidSp2:setIsSallow(true)
	fobidSp2:setTouchPriority(-(self.layerNum-1)*20-9)
	self.bgLayer:addChild(fobidSp2,1)
end

-- 船的列表
function alienTechDialogTab1:initTableView1()
	local function callBack1(...)
		return self:eventHandler1(...)
    end
    local hd= LuaEventHandler:createHandler(callBack1)
 	self.tv1=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(139,self.bgLayer:getContentSize().height-230-90),nil)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
    self.tv1:setPosition(ccp(28,50+80))
    self.bgLayer:addChild(self.tv1,3)
    self.tv1:setMaxDisToBottomOrTop(120)
end

-- 此类船所有科技的列表 纵向
function alienTechDialogTab1:initTableView2()
    local function callBack2(...)
       return self:eventHandler2(...)
    end
    local hd= LuaEventHandler:createHandler(callBack2)
	self.tv2=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(430,self.bgLayer:getContentSize().height-150),nil)
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.tv2:setPosition(ccp(168,40))
    self.bgLayer:addChild(self.tv2,2)
    self.tv2:setMaxDisToBottomOrTop(120)
end

-- 此类船所有科技buff的列表  横向
function alienTechDialogTab1:initTableView3()
	self.buffIconBgTab = {}
    local function callBack3(handler,fn,idx,cell)
        return self:eventHandler3(handler,fn,idx,cell)
    end
    local hd= LuaEventHandler:createHandler(callBack3)
    self.tv3=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(self.cellWidth-20,self.normalHeight-5),nil)
    self.tv3:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv3:setAnchorPoint(ccp(0,0))
    self.tv3:setPosition(ccp(9,18))
    return self.tv3
end

function alienTechDialogTab1:eventHandler1(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local treeCfg=alienTechVoApi:getTreeCfg()
		return SizeOfTable(treeCfg)
	elseif fn=="tableCellSizeForIndex" then
		local treeCfg=alienTechVoApi:getTreeCfg()
		local tmpSize=CCSizeMake(122,103)
		if idx==0 or idx==4 then
			tmpSize=CCSizeMake(122,103+60)
		end
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local cellSize = CCSizeMake(122,103)

		local tStr=""
		if idx==0 then
			tStr=getlocal("alien_tech_common_tank")
		elseif idx==4 then
			tStr=getlocal("alien_tech_special_tank")
		end

		local fsize = 20
	    if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
	    	fsize=18
	    end
		local tLabel=GetTTFLabelWrap(tStr,G_t11,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	    tLabel:setAnchorPoint(ccp(0.5,0.5))
		-- tLabel:setColor(G_ColorYellowPro)
		tLabel:setPosition(ccp(cellSize.width/2,60/2+cellSize.height))
		cell:addChild(tLabel,2)

		local treeCfg=alienTechVoApi:getTreeCfg()
		local cfg=treeCfg[idx+1]

		local function cellClick1()
			if self.tv1 and self.tv1:getScrollEnable()==true and self.tv1:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                
				self:cellClick1(idx)
			end
		end

		local tid=cfg.pic
		local id=(tonumber(tid) or tonumber(RemoveFirstChar(tid)))
		local tankSp=G_getTankPic(id,cellClick1)
		if tankSp then
			tankSp:setScale(100/tankSp:getContentSize().width)
			tankSp:setTouchPriority(-(self.layerNum-1)*20-7)
			tankSp:setPosition(ccp(cellSize.width/2,cellSize.height/2))
			cell:addChild(tankSp,2)
		end

		-- 普通状态
		local iconBg=CCSprite:createWithSpriteFrameName("select_cell_bg_1.png")
		iconBg:setAnchorPoint(ccp(0,0.5))
	    iconBg:setPosition(ccp(2.5,cellSize.height/2))
	   	cell:addChild(iconBg,1)
		
		-- 按下状态
		local iconBgDown=CCSprite:createWithSpriteFrameName("select_cell_bg_2.png")
		iconBgDown:setAnchorPoint(ccp(0,0.5))
	    iconBgDown:setPosition(ccp(2.5,cellSize.height/2))
	    iconBgDown:setVisible(false)
	   	cell:addChild(iconBgDown,1)

	   	local iconBgTb = { normal=iconBg, select=iconBgDown }
		table.insert(self.iconBgTab,idx+1,iconBgTb)
		if (idx+1)==self.selectIndex then
			iconBgTb.normal:setVisible(false)
			iconBgTb.select:setVisible(true)
		end

        if acAliencardVoApi then
			acAliencardVoApi:getHotIcon(tid,nil,cell,ccp(0,cellSize.height-10))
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

function alienTechDialogTab1:eventHandler2(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local treeCfg=alienTechVoApi:getTreeCfg()
		local cfg=treeCfg[self.selectIndex]
		local realCellNum = SizeOfTable(cfg.desc) + 1 -- +1是第一行总览
		local nullCellNum = 1 -- nullCellNum：空行的数量
		-- tv的显示区域必须铺满cell，展开时才不会出现位置错误
		if (self.bgLayer:getContentSize().height-150-realCellNum*self.normalHeight)>0 then
		 	nullCellNum = math.ceil((self.bgLayer:getContentSize().height-150-realCellNum*self.normalHeight)/self.normalHeight)
		end
		return (realCellNum+nullCellNum) 
	elseif fn=="tableCellSizeForIndex" then
		if self.expandIdx[self.selectIndex] and self.expandIdx[self.selectIndex]["k"..idx]~=nil then
			if idx==0 then
				tmpSize=CCSizeMake(self.cellWidth,self.normalHeight*2)
			else
				tmpSize=CCSizeMake(self.cellWidth,self.expandHeight)
			end
		else
			tmpSize=CCSizeMake(self.cellWidth,self.normalHeight)
		end
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		-- 科技树配置
		local treeCfg=alienTechVoApi:getTreeCfg()
		-- 此树所有科技的配置
		local cfg=treeCfg[self.selectIndex]
		-- 此树需要的前置科技
		local treeNeedCfg = cfg.unlockNeedTechLevel[idx]
		if idx<(SizeOfTable(cfg.desc)+1) then

			-- 是否已解锁，可点击展开，第一行终极buff永远可以展开
			local canExpandFlag = true
			if idx>0 and treeNeedCfg then
				if treeNeedCfg[1] and treeNeedCfg[2] and alienTechVoApi:getTechLevel(treeNeedCfg[1])~=treeNeedCfg[2] then
					canExpandFlag = false
				end
			end
			-- 当前展开状态
			local expanded=false
			if self.expandIdx[self.selectIndex] and self.expandIdx[self.selectIndex]["k"..idx]~=nil then
				expanded=true
			end
			if expanded==true then
				if idx==0 then
					cell:setContentSize(CCSizeMake(self.cellWidth,self.normalHeight*2))
				else
					cell:setContentSize(CCSizeMake(self.cellWidth,self.expandHeight))
				end
			else
				cell:setContentSize(CCSizeMake(self.cellWidth, self.normalHeight))
			end
			local rect = CCRect(0, 0, 50, 50)
			local capInSet = CCRect(20, 20, 10, 10)
			local function cellClick2(hd,fn,idx)
				if canExpandFlag==true then
					return self:cellClick2(idx)
				end
			end
			local headerSprie =LuaCCScale9Sprite:createWithSpriteFrameName("alien_tech_cell_bg.png",capInSet,cellClick2)
			headerSprie:ignoreAnchorPointForPosition(false)
			headerSprie:setAnchorPoint(ccp(0,0))
			headerSprie:setTag(1000+idx)
			headerSprie:setIsSallow(false)
			headerSprie:setTouchPriority(-(self.layerNum-1)*20-5)
			headerSprie:setPosition(ccp(0,cell:getContentSize().height-headerSprie:getContentSize().height))
			cell:addChild(headerSprie,1)

			if canExpandFlag==true then
				--显示加减号
				local btn
				if expanded==false then
					btn=CCSprite:createWithSpriteFrameName("newUI_moreBtn.png")
				else
					btn=CCSprite:createWithSpriteFrameName("newUI_lessBtn.png")
				end
				btn:setAnchorPoint(ccp(0,0))
				btn:setPosition(ccp(headerSprie:getContentSize().width-10-btn:getContentSize().width,5))
				headerSprie:addChild(btn)
				btn:setTag(self.extendSpTag)
			end

			-- 第一行显示此类科技所有开发点
			if idx==0 then

				local fontSize = 23
				if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
					fontSize = 20
				end
				-- 科技类的名字
				local techClassLb = GetTTFLabelWrap(getlocal("alien_tech_class_name_"..cfg.troopType),G_t11,CCSizeMake(360,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				-- techClassLb:setColor(G_ColorYellowPro)
			    techClassLb:setAnchorPoint(ccp(0.5,0.5))
				techClassLb:setPosition(ccp(headerSprie:getContentSize().width/3+40,headerSprie:getContentSize().height*2/3))
				headerSprie:addChild(techClassLb,1)
				-- 当前科技类的研发点数
				local point=alienTechVoApi:getPointByType(self.selectIndex)
		    	local str=getlocal("alien_tech_class_point",{point,cfg.totalPoint})
		    	self.totalPointLb=GetTTFLabelWrap(str,G_t11,CCSizeMake(360,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
			    -- self.totalPointLb:setColor(G_ColorYellowPro)
			    self.totalPointLb:setAnchorPoint(ccp(0.5,0.5))
				self.totalPointLb:setPosition(ccp(headerSprie:getContentSize().width/3+40,techClassLb:getPositionY()-techClassLb:getContentSize().height/2-20))
				headerSprie:addChild(self.totalPointLb,1)
			else
				-- 异星科技id
				local tid=cfg.desc[idx]
				local id=(tonumber(tid) or tonumber(RemoveFirstChar(tid)))
				local point=0
				local pointTb=alienTechVoApi:getPointTb()
				if pointTb[self.selectIndex] and pointTb[self.selectIndex][idx] then
					point=pointTb[self.selectIndex][idx]
				end
				local sprite
				if tankCfg[id].icon and tankCfg[id].icon~="" then
					sprite = CCSprite:createWithSpriteFrameName(tankCfg[id].icon)
					sprite:setAnchorPoint(ccp(0,0.5))
					sprite:setPosition(10,headerSprie:getContentSize().height/2)
					sprite:setScale(0.5)
					headerSprie:addChild(sprite,2)
				end

				-- 特战系列有角标
				if sprite and cfg.troopType>8 then
					local signSp = CCSprite:createWithSpriteFrameName("alien_tech_class_sign_"..cfg.troopType..".png")
					if signSp then
						signSp:setAnchorPoint(ccp(0,1))
				        signSp:setPosition(ccp(13,sprite:getContentSize().height-14))
				        sprite:addChild(signSp,1)
					end
				end

		        if acAliencardVoApi and sprite then
					acAliencardVoApi:getHotIcon(nil,cfg.desc[idx],sprite,ccp(0,sprite:getContentSize().height-10))
				end

				local str=getlocal(tankCfg[id].name)
				local isShowGai,tankGaiId=alienTechVoApi:getIsShowTankGai({tid})
				if isShowGai==true and tankGaiId then
		            local tGaiId=(tonumber(tankGaiId) or tonumber(RemoveFirstChar(tankGaiId)))
		            if tankCfg[tGaiId] then
		                local tankGaiName=getlocal(tankCfg[tGaiId].name)
		                str=str.."/"..tankGaiName
		            end
		        end
				local lbName=GetTTFLabelWrap(str,G_t11,CCSizeMake(320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
				lbName:setPosition(90,headerSprie:getContentSize().height/2+22)
				lbName:setAnchorPoint(ccp(0,0.5))
				headerSprie:addChild(lbName,2)
				-- lbName:setColor(G_ColorGreen)

				-- 已解锁显示研发点数
				if canExpandFlag==true then
					str=getlocal("alien_tech_point",{point,cfg.pointTab[idx]})
					local lbPoint=GetTTFLabelWrap(str,G_t11,CCSizeMake(260,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
					lbPoint:setPosition(90,headerSprie:getContentSize().height/2-22)
					lbPoint:setAnchorPoint(ccp(0,0.5))
					headerSprie:addChild(lbPoint,2)
				else
					-- 未解锁显示前置科技
					str=getlocal("alien_tech_need_front_tech")..getlocal("alien_tech_name_"..treeNeedCfg[1])
					local lbPoint=GetTTFLabelWrap(str,G_t12,CCSizeMake(340,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
					lbPoint:setPosition(90,headerSprie:getContentSize().height/2-22)
					lbPoint:setAnchorPoint(ccp(0,0.5))
					-- lbPoint:setColor(G_ColorRed)
					headerSprie:addChild(lbPoint,2)
				end
			end
			if expanded==true then
				self:initExpand(idx,cell)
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

function alienTechDialogTab1:eventHandler3(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local treeCfg=alienTechVoApi:getTreeCfg()
		local cfg=treeCfg[self.selectIndex]
		return SizeOfTable(cfg.subtreeId)
	elseif fn=="tableCellSizeForIndex" then
		return CCSizeMake(100,120)
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()
		local cellIndex = idx+1
		-- 科技树配置
	    local treeCfg=alienTechVoApi:getTreeCfg()
	    -- 此树所有科技的配置
	    local cfg=treeCfg[self.selectIndex]
	    -- 科技终极buffid
	    local subTreeId = cfg.subtreeId[cellIndex]
	    -- 终极buff的配置
	    local subTreeCfg = alienTechCfg.subtree[subTreeId]
	    -- 科技树的研发点数
	    local treeTechPoint = 0
	    for k,v in pairs(subTreeCfg.tech) do
	        treeTechPoint = treeTechPoint + alienTechVoApi:getTechLevel(v)
	    end
	    -- 当前buff的等级
	    local buffLevel = 0
		-- 判断当前是几级buff
	    for k,v in pairs(subTreeCfg.point) do
	        if treeTechPoint>=v then
	            buffLevel = k
	        end
	    end

        local function showTechInfo()
        	if self.tv3 and self.tv3:getScrollEnable()==true and self.tv3:getIsScrolled()==false then
	            if G_checkClickEnable()==false then
	                do
	                    return
	                end
	            else
	                base.setWaitTime=G_getCurDeviceMillTime()
	            end
	            if self.touchEnable==false then
	                do return end
	            end
	            PlayEffect(audioCfg.mouseClick)
	            smallDialog:showAlienTechBuffInfoDialog("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,self.selectIndex,cellIndex)
        	end
        end

        local buffIconPicName = "alien_tech_buff_icon_bg_"..buffLevel..".png"
        -- buff图标的背景
        local buffIconBg = LuaCCSprite:createWithSpriteFrameName(buffIconPicName,showTechInfo)
        local buffScale = 95/buffIconBg:getContentSize().width
        buffIconBg:setScale(buffScale)
        buffIconBg:setAnchorPoint(ccp(0.5,0.5))
        buffIconBg:setPosition(ccp(50,50))
        buffIconBg:setTouchPriority(-(self.layerNum-1)*20-4)
        cell:addChild(buffIconBg,1)

        -- 异星科技id
		local tankId=cfg.desc[cellIndex]
		tankId=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
        local icon = CCSprite:createWithSpriteFrameName(tankCfg[tankId].icon)
		icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(getCenterPoint(buffIconBg))
        buffScale = (73/icon:getContentSize().width)/buffScale
        icon:setScale(buffScale)
        buffIconBg:addChild(icon,-1)

        if self.buffIconBgTab[self.selectIndex]==nil then
        	self.buffIconBgTab[self.selectIndex] = {}
        end
        table.insert(self.buffIconBgTab[self.selectIndex],buffIconBg)

        local buffIndex = buffLevel<1 and 1 or buffLevel
        local levelSp = CCSprite:createWithSpriteFrameName(subTreeCfg.icon[buffIndex])
        if levelSp then
	        levelSp:setAnchorPoint(ccp(0,1))
	        levelSp:setPosition(ccp(7,icon:getContentSize().height-9))
	        icon:addChild(levelSp,1)
		end

        if buffLevel<1 then
        	icon:setColor(G_ColorGray)
        	if levelSp then
	        	levelSp:setColor(G_ColorGray)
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

function alienTechDialogTab1:getLine(lineType,color,rotation,anchorPoint)
	local picStr=""
	if lineType==1 then
		if color==1 then
			picStr="treeGray1.png"
		else
			picStr="treeYellow1.png"
		end
	else
		if color==1 then
			picStr="treeGray2.png"
		else
			picStr="treeYellow2.png"
		end
	end
	local line=CCSprite:createWithSpriteFrameName(picStr)
	-- local line=CCSprite:createWithSpriteFrameName("lineWhite.png")
	-- if color then
	-- 	line:setColor(color)
	-- end
	if anchorPoint then
		line:setAnchorPoint(anchorPoint)
	end
	-- if lineType==1 then
	-- 	local lineSize=line:getContentSize()
	-- 	-- line:setScaleX(self.lineWidth/lineSize.width)
	-- 	line:setScaleY(length/lineSize.height)
	-- end
	if rotation then
		line:setRotation(rotation)
	end
	return line
end


function alienTechDialogTab1:cellClick1(idx)
	for k,v in pairs(self.iconBgTab) do
		if k==(idx+1) then
			v.select:setVisible(true)
			v.normal:setVisible(false)
		else
			v.select:setVisible(false)
			v.normal:setVisible(true)
		end
	end

	self.selectIndex=idx+1
	if self.totalPointLb then
		local treeCfg=alienTechVoApi:getTreeCfg()
		local cfg=treeCfg[idx+1]
		local point=alienTechVoApi:getPointByType(self.selectIndex)
    	local str=getlocal("alien_tech_class_point",{point,cfg.totalPoint})
		self.totalPointLb:setString(str)
	end

	if self.tv2 then
		self.tv2:reloadData()
	end
end

--点击了cell或cell上某个按钮
function alienTechDialogTab1:cellClick2(idx)
    if self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        if self.expandIdx[self.selectIndex]==nil then
        	self.expandIdx[self.selectIndex]={}
        end
        if self.expandIdx[self.selectIndex]["k"..(idx-1000)]==nil then
            self.expandIdx[self.selectIndex]["k"..(idx-1000)]=idx-1000
            self.tv2:openByCellIndex(idx-1000,self.normalHeight)
        else
            self.expandIdx[self.selectIndex]["k"..(idx-1000)]=nil
            if (idx-1000)==0 then
            	self.tv2:closeByCellIndex(idx-1000,self.normalHeight*2)
            else
	            self.tv2:closeByCellIndex(idx-1000,self.expandHeight)
			end
			if self.expandBtnTab[idx-1000] then
				for k,v in pairs(self.expandBtnTab[idx-1000]) do
					if v and v.setVisible then
						v:setVisible(false)
					end
				end

			end
            if self.expandIconBgTab[idx-1000] then
            	for k,v in pairs(self.expandIconBgTab[idx-1000]) do
            		if v and v.setVisible then
            			v:setVisible(false)
            		end
            	end
            end
            if (idx-1000)==0 and self.buffIconBgTab[self.selectIndex] then
            	for k,v in pairs(self.buffIconBgTab[self.selectIndex]) do
            		if v and v.setVisible then
            			v:setVisible(false)
            		end
            	end
            end
        end
    end
end

function alienTechDialogTab1:initExpand(idx,cell)
	if cell then

		local rect = CCRect(0, 0, 50, 50)
		local capInSet = CCRect(20, 20, 10, 10)
		local function touchHander()

		end
		local exBg=LuaCCScale9Sprite:createWithSpriteFrameName("alien_tech_content_bg.png",capInSet,touchHander)
		if idx==0 then
			exBg:setContentSize(CCSize(self.cellWidth-8,self.normalHeight*2-self.normalHeight-5))
		else
			exBg:setContentSize(CCSize(self.cellWidth-8,self.expandHeight-self.normalHeight-5))
		end
		exBg:setAnchorPoint(ccp(0,0))
		exBg:setPosition(ccp(4,13))
		exBg:setTag(2) -- 底层会找cell下tag为2的精灵，然后执行渐隐的动画，如果不设置tag为2，则直接显示隐藏，没有动画
		cell:addChild(exBg,0)

		if idx==0 then
            local techBuffListTv = self:initTableView3()
            cell:addChild(techBuffListTv,1)
		else
			idx = idx - 1

			-- 取得异星科技当前版本的科技类配置
			local treeCfg=alienTechVoApi:getTreeCfg()
			-- 取得此类的科技树配置
			local cfg=treeCfg[self.selectIndex]
			-- 终极buff的id
			local subTreeId = cfg.subtreeId[idx+1]
			-- 终极buff的配置
			local subTreeCfg = alienTechCfg.subtree[subTreeId]
			-- 当前科技树的最大研发点数
			local treeTotalPoint = cfg.pointTab[idx+1] or 0
			-- 科技树的研发点数
		    local treeTechPoint = 0
		    for k,v in pairs(subTreeCfg.tech) do
		        treeTechPoint = treeTechPoint + alienTechVoApi:getTechLevel(v)
		    end
		    -- 当前buff的等级
		    local buffLevel = 0
			-- 判断当前是几级buff
		    for k,v in pairs(subTreeCfg.point) do
		        if treeTechPoint>=v then
		            buffLevel = k
		        end
		    end

			-- 显示终极buff的背景
			local alienBuffBg = LuaCCScale9Sprite:createWithSpriteFrameName("alien_tech_buff_bg.png",CCRect(35,35,1,1),function () end)
			alienBuffBg:setContentSize(CCSizeMake(414,120))
			alienBuffBg:setAnchorPoint(ccp(0.5,1))
			alienBuffBg:setPosition(ccp(exBg:getContentSize().width/2,exBg:getContentSize().height-10))
			alienBuffBg:setTouchPriority(-(self.layerNum-1)*20-1)
			exBg:addChild(alienBuffBg,1)
			
			local buffFontSize = 20
			if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
				buffFontSize = 14
			end
			local buffIndex = buffLevel<1 and 1 or buffLevel
			local buffNameStr = getlocal(subTreeCfg.buffName[buffIndex])
			-- buff名称
			local buffNameLb = GetTTFLabelWrap(buffNameStr,G_t11,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			buffNameLb:setAnchorPoint(ccp(0,0.5))
			buffNameLb:setPosition(ccp(10,alienBuffBg:getPositionY()-alienBuffBg:getContentSize().height/3))
			exBg:addChild(buffNameLb,1)

			-- 进度文字
			local progressLb = GetTTFLabelWrap(getlocal("activity_jinjiezhuangbei_1"),buffFontSize,CCSizeMake(90,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
			progressLb:setAnchorPoint(ccp(0,0.5))
			progressLb:setPosition(ccp(10,alienBuffBg:getPositionY()-alienBuffBg:getContentSize().height*2/3))
			exBg:addChild(progressLb,1)

			-- buff进度条背景
            local loadingBk1 = CCSprite:createWithSpriteFrameName("alien_tech_bar_bg.png")
            loadingBk1:setAnchorPoint(ccp(1,0.5))
            loadingBk1:setPosition(ccp(200,progressLb:getPositionY()))
            exBg:addChild(loadingBk1,1)
            local loadingBk2 = CCSprite:createWithSpriteFrameName("alien_tech_bar_bg.png")
            loadingBk2:setFlipX(true)
            loadingBk2:setAnchorPoint(ccp(0,0.5))
            loadingBk2:setPosition(ccp(200,progressLb:getPositionY()))
            exBg:addChild(loadingBk2,1)

			-- buff进度条
			local psSprite1 = CCSprite:createWithSpriteFrameName("alien_tech_bar_"..buffLevel..".png")
	        local timerSprite = CCProgressTimer:create(psSprite1)
	        timerSprite:setMidpoint(ccp(0,1))
	        timerSprite:setBarChangeRate(ccp(1,0))
	        timerSprite:setType(kCCProgressTimerTypeBar)
	        timerSprite:setPosition(ccp(200,progressLb:getPositionY()))
	        timerSprite:setTag(99)
	        exBg:addChild(timerSprite,2)
	        timerSprite:setPercentage((treeTechPoint/treeTotalPoint)*100) -- 设置初始百分比的值
	        -- x/x
            local label = GetTTFLabel(treeTechPoint.."/"..treeTotalPoint,G_t11)
            label:setPosition(ccp(200,progressLb:getPositionY()))
            exBg:addChild(label,3)
            
            -- 进度条与icon的衔接
            local connectSp = CCSprite:createWithSpriteFrameName("alien_tech_bar_connect.png")
            connectSp:setAnchorPoint(ccp(0.5,0.5))
            connectSp:setPosition(ccp(200+loadingBk1:getContentSize().width+connectSp:getContentSize().width/2-5,progressLb:getPositionY()+2))
            exBg:addChild(connectSp,1)

            local function showTechInfo(object,name,tag)
            	if self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then
		            if G_checkClickEnable()==false then
		                do
		                    return
		                end
		            else
		                base.setWaitTime=G_getCurDeviceMillTime()
		            end
		            if self.touchEnable==false then
		                do return end
		            end
		            PlayEffect(audioCfg.mouseClick)
		            smallDialog:showAlienTechBuffInfoDialog("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,self.selectIndex,idx+1)
	        	end
	        end
            local buffIconPicName = "alien_tech_buff_icon_bg_"..buffLevel..".png"
            -- buff图标的背景
            local buffIconBg = LuaCCSprite:createWithSpriteFrameName(buffIconPicName,showTechInfo)
            local buffScale = 0.7
            buffIconBg:setScale(0.7)
            buffIconBg:setAnchorPoint(ccp(0.5,0.5))
            buffIconBg:setPosition(ccp(357,alienBuffBg:getPositionY()-alienBuffBg:getContentSize().height/2))
            buffIconBg:setTouchPriority(-(self.layerNum-1)*20-2)
            buffIconBg:setTag(199)
            exBg:addChild(buffIconBg,2)

            -- 异星科技id
			local tankId=cfg.desc[idx+1]
			tankId=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
            -- buff图标
            local buffIcon
            if buffLevel>0 then
            	buffIcon = CCSprite:createWithSpriteFrameName(tankCfg[tankId].icon)
            else
            	buffIcon = GraySprite:createWithSpriteFrameName(tankCfg[tankId].icon)
            end
	        buffIcon:setPosition(getCenterPoint(buffIconBg))
	        buffScale = (70/buffIcon:getContentSize().width)/buffScale
	        buffIcon:setScale(buffScale)
	        buffIconBg:addChild(buffIcon,-1)
	        
	        -- 等级小图标
	        local levelSp = CCSprite:createWithSpriteFrameName(subTreeCfg.icon[buffIndex])
	        if levelSp then
		        levelSp:setAnchorPoint(ccp(0,1))
		        levelSp:setPosition(ccp(7,buffIcon:getContentSize().height-9))
		        buffIcon:addChild(levelSp,1)
			end
	        
		    if buffLevel>0 then
		        -- -- 按钮点击加粒子特效
	         --    local iconEffectParticle = CCParticleSystemQuad:create("public/alienTech/particle/icon_ particle_"..buffLevel..".plist")
	         --    iconEffectParticle:setPositionType(kCCPositionTypeGrouped)
	         --    iconEffectParticle:setPosition(buffIconBg:getPosition())
	         --    iconEffectParticle:setAutoRemoveOnFinish(true) -- 自动移除
	         --    exBg:addChild(iconEffectParticle,3)

	            -- self.buffParticleTab[idx+1] = iconEffectParticle
	        else
	        	if levelSp then
		        	levelSp:setColor(G_ColorGray)
	        	end
		    end

		    -- 加深色的背景
		    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
		    local contentBg = CCSprite:create("public/superEquip/superEquipGetBigBg.jpg")
		    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
			CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
		    contentBg:setAnchorPoint(ccp(0.5,0.5))
		    contentBg:setPosition(getCenterPoint(exBg))
		    contentBg:setScaleX((exBg:getContentSize().width-6)/contentBg:getContentSize().width)
		    contentBg:setScaleY((exBg:getContentSize().height-6)/contentBg:getContentSize().height)
		    exBg:addChild(contentBg,0)

		    self.expandBtnTab[idx+1]={}

		    local function showTankInfoDialog(tag,object)
		    	if self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then
		            if G_checkClickEnable()==false then
		                do
		                    return
		                end
		            else
		                base.setWaitTime=G_getCurDeviceMillTime()
		            end
		            if self.touchEnable==false then
		                do return end
		            end
		            PlayEffect(audioCfg.mouseClick)
		            require "luascript/script/componet/tankInfoDialog"
	                tankInfoDialog:create(sceneGame,tag,self.layerNum+1)
	        	end
		    end

		    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showTankInfoDialog,tankId)
		    local tankInfoBtn = CCMenu:createWithItem(infoItem)
		    tankInfoBtn:setPosition(ccp(exBg:getContentSize().width * 0.2,130))
		    tankInfoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
		    exBg:addChild(tankInfoBtn)
		    table.insert(self.expandBtnTab[idx+1],tankInfoBtn)

            if base.alienTechResetSwitch == 1 then
	            local function isSureReset(selectIndex,tankIndex)
	            	if self.selectIndex == selectIndex then
		            	self:isSureReset(tankIndex)
		            end
	            end

			    local function showTechResetPanel(tag,object)
			    	if self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then
			            if G_checkClickEnable()==false then
			                do
			                    return
			                end
			            else
			                base.setWaitTime=G_getCurDeviceMillTime()
			            end
			            if self.touchEnable==false then
			                do return end
			            end
			            PlayEffect(audioCfg.mouseClick)
				    	if alienTechVoApi:checkIfCanReset(self.selectIndex,tag) == true then
					    	if self.resetSmallDialog ~= nil then
			                    self.resetSmallDialog:close()
			                    self.resetSmallDialog = nil
			                end
			                require "luascript/script/game/scene/gamedialog/alienTechDialog/alienTechResetSmallDialog"
			                self.resetSmallDialog=alienTechResetSmallDialog:new(self.selectIndex,tag)
			                self.resetSmallDialog:init(self.layerNum+1,isSureReset)
			            end
			        end
			    end

			    local resetItem = GetButtonItem("btnReset.png","btnReset_down.png","btnReset_down.png",showTechResetPanel,idx+1)
			    local resetBtn = CCMenu:createWithItem(resetItem)
			    resetBtn:setPosition(ccp(exBg:getContentSize().width * 0.8,130))
			    resetBtn:setTouchPriority(-(self.layerNum-1)*20-4)
			    exBg:addChild(resetBtn)
			    if alienTechVoApi:checkIfCanReset(self.selectIndex,idx+1) == false then
			    	resetItem:setEnabled(false)
			    end
			    table.insert(self.expandBtnTab[idx+1],resetBtn)
			end

            -- 初始化科技模块
			local bgWidth,bgHeight=exBg:getContentSize().width,exBg:getContentSize().height-100
			local fx=65+3
			local fy=80
			local wSpace=(bgWidth-fx*2)/3
			local lineHeight=50-2
			local heightSpace=4.5

			local num=8
			local tech=cfg.tech
			local bNum=idx*11+1
			local eNum=idx*11+11
			if tech[bNum+2]==0 then
				num=7
			end

			local lineTb={}
			for i=1,num do
				local lType=1
				if num==7 then
					lType=0
				end
				
				lineTb[i]={}
				local lineType=1
				local color=alienTechVoApi:getLineIsUnlock(i,lType,self.selectIndex,idx)
				local rotation=0
				local lineX,lineY
				local anchorPoint
				-- local addLength=self.lineWidth
				if i>=num-7 and i<=num-4 then
					lineType=1
					-- color=2
					rotation=0
					for k=1,3 do
						lineX,lineY=fx+(i-1)*wSpace,bgHeight-fy-lineHeight*k
						if num==7 and i==num-4 then
							lineX,lineY=fx+wSpace/2+wSpace*2,bgHeight-fy-lineHeight*k
						end
						table.insert(lineTb[i],{lineType,color,rotation,lineX,lineY})
					end
				elseif i>=num-3 and i<=num-2 then
					if (idx+1)==SizeOfTable(cfg.desc) and (tech[bNum+9]==nil or tech[bNum+9]==0) and (tech[bNum+10]==nil or tech[bNum+10]==0) and i==num-2 then
					else
						-- color=1
						local minNum=num-3
						for k=1,7 do
							local isInsert=true
							lineType=1
							if k==3 or k==4 then
								lineType=2
							end
							rotation=0
							if k==3 or k==5 then
								if num==7 and i==num-2 and k==5 then
								else
									rotation=90
								end
							end
							if k==1 or k==2 then
								if num==7 and i==num-2 then
									if k==1 then
										lineX,lineY=fx+wSpace*2.5,bgHeight-fy-lineHeight*4
									elseif k==2 then
										isInsert=false
									end
								else
									lineX,lineY=fx+(k-1)*wSpace+(i-minNum)*wSpace*2,bgHeight-fy-lineHeight*4
								end
							elseif k==3 or k==4 then
								if num==7 and i==num-2 then
									isInsert=false
								else
									lineX,lineY=fx+(k-3)*wSpace+(i-minNum)*wSpace*2,bgHeight-fy-lineHeight*5
								end
							elseif k==5 then
								lineX,lineY=fx+wSpace/2+(i-minNum)*wSpace*2,bgHeight-fy-lineHeight*5
							elseif k==6 then
								lineX,lineY=fx+wSpace/2+(i-minNum)*wSpace*2,bgHeight-fy-lineHeight*5.5-heightSpace
							elseif k==7 then
								lineX,lineY=fx+wSpace/2+(i-minNum)*wSpace*2,bgHeight-fy-lineHeight*6.5-heightSpace
							end
							if isInsert==true then
								table.insert(lineTb[i],{lineType,color,rotation,lineX,lineY})
							end
						end
					end
				elseif i==num-1 then
					if (idx+1)~=SizeOfTable(cfg.desc) then
						-- color=1
						for k=1,10 do
							lineType=1
							if k==3 or k==4 then
								lineType=2
							end
							rotation=0
							if k==3 or k==5 or k==6 or k==7 then
								rotation=90
							end
							if k==1 or k==2 then
								lineX,lineY=fx+wSpace/2+(k-1)*wSpace*2,bgHeight-fy-lineHeight*7.5-heightSpace
							elseif k==3 or k==4 then
								lineX,lineY=fx+wSpace/2+(k-3)*wSpace*2,bgHeight-fy-lineHeight*8.5-heightSpace
							elseif k==5 or k==6 or k==7 then
								lineX,lineY=bgWidth/2+(k-6)*wSpace/2,bgHeight-fy-lineHeight*8.5-heightSpace
							elseif k==8 or k==9 then
								lineX,lineY=bgWidth/2,bgHeight-fy-lineHeight*(k+1)-heightSpace*2
							end
							table.insert(lineTb[i],{lineType,color,rotation,lineX,lineY})
						end
					end
				elseif i==num then
					if (idx+1)~=SizeOfTable(cfg.desc) then
						-- color=1
						for k=1,3 do
							rotation=0
							lineX,lineY=bgWidth/2,bgHeight-fy-lineHeight*(k+10)-heightSpace*2
							table.insert(lineTb[i],{lineType,color,rotation,lineX,lineY})
						end
					end
				end
				for k,v in pairs(lineTb[i]) do
					local lineType,color,rotation,lineX,lineY,anchorPoint=v[1],v[2],v[3],v[4],v[5],v[6]
					-- local lineSp=self:getLine(length,color,isHorizontal,anchorPoint)
					local lineSp=self:getLine(lineType,color,rotation,anchorPoint)
					lineSp:setPosition(ccp(lineX,lineY))
					exBg:addChild(lineSp,1)
				end

			end

			self.expandIconBgTab[idx+1]={}
			for i=bNum,eNum do
				local techId=tech[i]
				local index=i-bNum

				if techId and techId~=0 then
					local tCfg=alienTechCfg.talent[techId]
					local icon=tCfg[alienTechCfg.keyCfg.icon][1]
	                local subIcon=tCfg[alienTechCfg.keyCfg.icon][2]
					local maxLv=tCfg[alienTechCfg.keyCfg.maxLv]
					local isUnlock=alienTechVoApi:getTechIsUnlock(techId,self.selectIndex)

					local function clickIcon()
						if self and self.tv2 and self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then
							if G_checkClickEnable()==false then
								do
									return
								end
							else
								base.setWaitTime=G_getCurDeviceMillTime()
							end
							PlayEffect(audioCfg.mouseClick)


							local function upgradeSkill(refreshFlag)
								if refreshFlag then
									self:refresh()
								else
									local tPoint=alienTechVoApi:getPointByTypeIndex(self.selectIndex,idx+1)
									alienTechVoApi:setPointByTypeIndex(self.selectIndex,idx+1,tPoint+1)
								end
							end
							smallDialog:showAlienTechInfoDialog("TankInforPanel.png",CCSizeMake(550,820),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,upgradeSkill,self.selectIndex,techId,cfg.desc[idx+1])

						end
					end

	                local tSize=80
					local tIcon
					local tSubIcon
					if isUnlock==true then
						-- tIcon=LuaCCSprite:createWithSpriteFrameName(icon,clickIcon)
						-- tIcon:setTouchPriority(-(self.layerNum-1)*20-2)
						tIcon=CCSprite:createWithSpriteFrameName(icon)		
						if subIcon and subIcon~="" then
							tSubIcon=CCSprite:createWithSpriteFrameName(subIcon)
						end
					else
						tIcon=GraySprite:createWithSpriteFrameName(icon)
						if subIcon and subIcon~="" then
							tSubIcon=GraySprite:createWithSpriteFrameName(subIcon)
						end
					end
	                local tScale=tSize/tIcon:getContentSize().width
					tIcon:setScale(tScale)
					if tSubIcon then
						tSubIcon:setScale((25/tSubIcon:getContentSize().height)/tScale)
						tSubIcon:setAnchorPoint(ccp(0,1))
						tSubIcon:setPosition(ccp(9,tIcon:getContentSize().height-9))
						tIcon:addChild(tSubIcon,1)
					end
					if acAliencardVoApi and tIcon then
						acAliencardVoApi:getHotIcon(nil,cfg.desc[idx+1],tIcon,ccp(0,tIcon:getContentSize().height-10))
					end

					local posX,posY
					if index>=0 and index<=3 then
						if num==7 and (index==2 or index==3) then
							posX,posY=fx+2.5*wSpace,bgHeight-fy
						else
							posX,posY=fx+index*wSpace,bgHeight-fy
						end
					elseif index>=4 and index<=7 then
						if num==7 and (index==6 or index==7) then
							posX,posY=fx+2.5*wSpace,bgHeight-fy-lineHeight*3.5
						else
							posX,posY=fx+(index-4)*wSpace,bgHeight-fy-lineHeight*3.5
						end
					elseif index>=8 and index<=9 then
						posX,posY=fx+((1/2)+(index-8)*2)*wSpace,bgHeight-fy-lineHeight*7
					else
						posX,posY=bgWidth/2,bgHeight-fy-lineHeight*11
					end
	                local iconBg=LuaCCSprite:createWithSpriteFrameName("Icon_BG.png",clickIcon)
	                iconBg:setTouchPriority(-(self.layerNum-1)*20-2)
	                iconBg:setScale(tSize/iconBg:getContentSize().width)
	                iconBg:setPosition(ccp(posX,posY))
					exBg:addChild(iconBg,3)
					tIcon:setPosition(getCenterPoint(iconBg))
					iconBg:addChild(tIcon,1)
					-- tIcon:setPosition(ccp(posX,posY))
					-- exBg:addChild(tIcon,4)
					table.insert(self.expandIconBgTab[idx+1],iconBg)

					-- 当前科技模块的等级
					local level=alienTechVoApi:getTechLevel(techId)
					local levelBgPicName = "alien_tech_level_bg_1.png"
					if level>=maxLv then
						levelBgPicName = "alien_tech_level_bg_2.png"
					end
					-- 背景
					local levelBg = CCSprite:createWithSpriteFrameName(levelBgPicName)
					levelBg:setAnchorPoint(ccp(1,0.5))
					levelBg:setPosition(ccp(tIcon:getContentSize().width,levelBg:getContentSize().height/2))
					levelBg:setScale(1/tScale)
					tIcon:addChild(levelBg,1)

					-- 文字
					local str=getlocal("scheduleChapter",{level,maxLv})
					local pNumLb=GetTTFLabel(str,17)
					pNumLb:setAnchorPoint(ccp(0.5,0.5))
					pNumLb:setPosition(getCenterPoint(levelBg))
					levelBg:addChild(pNumLb,1)
				end

			end
		end
	end
end

function alienTechDialogTab1:refresh()
	if self.tv2 then
		local recordPoint=self.tv2:getRecordPoint()
		self.tv2:reloadData()
		self.tv2:recoverToRecordPoint(recordPoint)
	end

	if self.totalPointLb then
		local treeCfg=alienTechVoApi:getTreeCfg()
		local cfg=treeCfg[self.selectIndex]
		local point=alienTechVoApi:getPointByType(self.selectIndex)
		local str=getlocal("alien_tech_class_point",{point,cfg.totalPoint})
		self.totalPointLb:setString(str)
	end
		
end

function alienTechDialogTab1:isSureReset(theIndex)
	local treeCfg = alienTechVoApi:getTreeCfg()
	local cfg = treeCfg[self.selectIndex]
	local tankId=cfg.desc[theIndex]
	tankId=(tonumber(tankId) or tonumber(RemoveFirstChar(tankId)))
	local function yesToReset()
    	local needGemsNum = alienTechVoApi:getResetCost(self.selectIndex,theIndex)
		if needGemsNum>playerVoApi:getGems() then --金币不足
	        GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),self.layerNum+1,needGemsNum)
	    else
			if alienTechVoApi:checkIfCanReset(self.selectIndex,theIndex) == true then
				local function onRequestEnd(fn,data)
					local ret,sData=base:checkServerData(data)
					if ret==true then
		                --扣除钻石
			            playerVoApi:setGems(playerVoApi:getGems()-needGemsNum)

						--添加奖励，显示奖励获得动画
						local award=alienTechVoApi:resetGetProp(self.selectIndex,theIndex)--FormatItem(sData.data.resetReward) or {}
		                for k,v in pairs(award) do
		                    G_addPlayerAward(v.type,v.key,v.id,v.num)
		                end
		                G_showRewardTip(award, true)

		                if sData.data and sData.data.alien then
			                alienTechVoApi:setTechData(sData.data.alien)
			            end
		                --清空科技点数
			            alienTechVoApi:setPointByTypeIndex(self.selectIndex,theIndex,0)

		                --回调函数，刷新界面显示
						self:refresh()
					end
				end
				socketHelper:alienTechReset(cfg.troopType,theIndex,onRequestEnd)
			end
		end
    end
    if tankId and tankCfg[tankId] then
	    local tankName = getlocal(tankCfg[tankId].name)
	    local tipStr = getlocal("alienTechReset_tip",{tankName})
    	smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),yesToReset,getlocal("dialog_title_prompt"),tipStr,nil,nil,self.layerNum+1)
    end
end

function alienTechDialogTab1:tick()
	
end

function alienTechDialogTab1:dispose()
	self.tv1=nil
	self.tv2=nil
	self.tv3=nil
	self.iconBgTab=nil
	self.selectIndex=1
	self.expandIdx=nil
	self.expandBtnTab = nil
    self.expandIconBgTab=nil
    self.buffIconBgTab=nil
    self.buffParticleTab=nil

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/superEquip/superEquipGetBigBg.jpg")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/dimensionalWar/dimensionalWar.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/dimensionalWar/dimensionalWar.pvr.ccz")
end





