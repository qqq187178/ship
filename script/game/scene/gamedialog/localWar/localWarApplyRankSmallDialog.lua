localWarApplyRankSmallDialog=newSmallDialog:new()

function localWarApplyRankSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.pageCellNum=10
	self.cellHeight=100

	G_ap("public/acXrdz/acXrdz")
	return nc
end

function localWarApplyRankSmallDialog:disposeOther()
    G_rp("public/acXrdz/acXrdz")
end

function localWarApplyRankSmallDialog:initOtherParams(params)
    if params then
        
    end
end

function localWarApplyRankSmallDialog:initContent()
	local topBkg = G_addScale9Sp(self.bgLayer,ccp(10,self.conH+10),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(self.conW-20,40),{anchorCcp=ccp(0,1)})
    G_addLb(topBkg,ccp(80,G_getH(topBkg)*0.5),getlocal("rank"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(topBkg,ccp(80+150,G_getH(topBkg)*0.5),getlocal("allianceWar_pointRankTitle"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(topBkg,ccp(80+300,G_getH(topBkg)*0.5),getlocal("alliance_list_scene_alliance_name"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

	self.tvHeight=self.conH-68
    local function callBack(...)
    	return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(0,20)
    self.contentBg:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(self.cellHeight)

end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function localWarApplyRankSmallDialog:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		local num=(#localWarVoApi:getApplyRank())
        if(num > self.pageCellNum)then
        	return self.pageCellNum
        else
    		return num
        end
	elseif fn=="tableCellSizeForIndex" then
		return CCSizeMake(self.conW,self.cellHeight)
	elseif fn=="tableCellAtIndex" then
    	local cell=CCTableViewCell:new()
    	cell:autorelease()

    	local applyList=localWarVoApi:getApplyRank()
    	local cellData=applyList[idx+1]

    	local widthSpace = 90
    	local height = self.cellHeight*0.5
    	local capInSet = CCRect(40, 40, 10, 10);
        local capInSetNew=CCRect(20, 20, 10, 10)
    	local function cellClick1(hd,fn,idx)
        end
        if idx==0 then
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_xrdz_rankBg1.png",capInSetNew,cellClick1)
        elseif idx==1 then
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_xrdz_rankBg2.png",capInSetNew,cellClick1)
        elseif idx==2 then
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_xrdz_rankBg3.png",capInSetNew,cellClick1)
        else
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_xrdz_rankBg.png",capInSet,cellClick1)
        end
        backSprie:setContentSize(CCSizeMake(521, self.cellHeight-4))
        backSprie:ignoreAnchorPointForPosition(false)
        backSprie:setAnchorPoint(ccp(0,1))
        backSprie:setPosition(8, self.cellHeight)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie,1)

        local rankLabel=GetTTFLabel(idx+1,G_t6)
        rankLabel:setPosition(widthSpace,height)
        cell:addChild(rankLabel,2)
        
        local rankSp
        if idx+1==1 then
            rankSp=CCSprite:createWithSpriteFrameName("top1.png")
        elseif idx+1==2 then
            rankSp=CCSprite:createWithSpriteFrameName("top2.png")
        elseif idx+1==3 then
            rankSp=CCSprite:createWithSpriteFrameName("top3.png")
        end
        if rankSp then
            rankSp:setAnchorPoint(ccp(0.5, 0.5))
            rankSp:setPosition(ccp(widthSpace-5,height))
            backSprie:addChild(rankSp,3)
            rankLabel:setVisible(false)
        end

        local powerLabel=GetTTFLabel(cellData.point,G_t6)
        powerLabel:setPosition(widthSpace+150,height)
        cell:addChild(powerLabel,2)

        local valueLabel=GetTTFLabel(cellData.name,G_t6)
        valueLabel:setPosition(widthSpace+300,height)
        cell:addChild(valueLabel,2)
        valueLabel:setColor(G_ColorBlue)

    	return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

	end
end
