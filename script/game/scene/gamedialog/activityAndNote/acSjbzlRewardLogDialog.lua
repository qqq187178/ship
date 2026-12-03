acSjbzlRewardLogDialog=smallDialog:new()

function acSjbzlRewardLogDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acSjbzlRewardLogDialog:showRewardsRecordDialog(bgSrc,size,inRect,title,content,isuseami,layerNum,callBackHandler,scrollEnable,recordNum,addStr)
    local sd=acSjbzlRewardLogDialog:new()
    sd:initRewardsRecordDialog2(bgSrc,size,inRect,title,content,isuseami,layerNum,callBackHandler,scrollEnable,recordNum,addStr)
end

function acSjbzlRewardLogDialog:initRewardsRecordDialog2(bgSrc,size,inRect,title,content,isuseami,layerNum,callBackHandler,scrollEnable,recordNum,addStr)
    self.isTouch=istouch
    self.isUseAmi=isuseami
    size = CCSizeMake(540, 720)
    inRect = CCRect(266, 60, 1, 1)
    local function touchHander()   
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("wroldCup_window.png",CCRect(268, 50, 1, 1),touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()
    local recordCount=recordNum or 15
    local scrollFlag=scrollEnable or false

  	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    local titleLb=GetTTFLabelWrap(title,22,CCSizeMake(size.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(ccp(size.width/2,size.height-23))
    titleLb:setColor(G_ColorWhite)
    self.bgLayer:addChild(titleLb)

    local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end

    local closeBtnItem = GetButtonItem6("worldCup_close2.png",close);
    closeBtnItem:setPosition(self.bgSize.width-30,self.bgSize.height-23)
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(0,0)
    self.bgLayer:addChild(closeBtn)

    local noticeLb=GetTTFLabelWrap(getlocal("activity_xinchunhongbao_repordMax",{recordCount}),20,CCSizeMake(size.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    noticeLb:setAnchorPoint(ccp(0.5,0))
    noticeLb:setPosition(ccp(size.width/2,100))
    if recordCount>0 then
	    self.bgLayer:addChild(noticeLb)
	end
	local bgSpY = noticeLb:getPositionY()+noticeLb:getContentSize().height+10
    local bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),touchHander)
	bgSp:setContentSize(CCSizeMake(size.width-8,size.height-60-bgSpY))
    bgSp:setAnchorPoint(ccp(0.5,0))
    bgSp:setPosition(ccp(size.width/2,bgSpY))
    bgSp:setOpacity(0)
    self.bgLayer:addChild(bgSp)

    local tvWidth=bgSp:getContentSize().width
    local tvHeight=bgSp:getContentSize().height
    local cellHeight=130
    local addHeight = 0
    if addStr then
    	addHeight=40
    	cellHeight=cellHeight+addHeight
    end
    local cellWidth=tvWidth
    local cellNum=SizeOfTable(content)
    local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight+5)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            if content[idx+1] then
	   			local rewards=content[idx+1].award
	   			local time=content[idx+1].time
	   			local desc=content[idx+1].desc
	   			local addstr=""
	   			if addStr and content[idx+1].addStr then
	   				addstr=content[idx+1].addStr
	   			end
	   			-- local colorTb=content[idx+1].colorTb
	   			local timeStr=""
	   			if time then
	   				timeStr=G_getDataTimeStr(time)
	   			end
	   			local function bgClick( ... )
	   				-- body
	   			end
			    local bgSprite=LuaCCScale9Sprite:createWithSpriteFrameName("worldCup_bg.png",CCRect(9,9,2,2),bgClick)
		        bgSprite:setContentSize(CCSizeMake(cellWidth-8,cellHeight))
			    bgSprite:setAnchorPoint(ccp(0.5,0.5))
			    bgSprite:setPosition(ccp(cellWidth/2,cellHeight/2))
			    cell:addChild(bgSprite)

		        local lb=GetTTFLabel(timeStr,20)
	            lb:setAnchorPoint(ccp(1,0))
	            lb:setPosition(ccp(bgSprite:getContentSize().width-30,cellHeight-35))
                lb:setColor(ccc3(58,96,83))
	            bgSprite:addChild(lb,1)

	            -- local promptLb,lbHeight=G_getRichTextLabel(desc,colorTb,20,cellWidth-200,kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,0,true)

                local promptLb = GetTTFLabel(desc,20)
	            promptLb:setAnchorPoint(ccp(0,1))
	            bgSprite:addChild(promptLb)
	            promptLb:setPosition(ccp(10,cellHeight-5))
                promptLb:setColor(ccc3(58,96,83))
	            if addStr then
		            local addlb=GetTTFLabel(addstr,20)
		            addlb:setAnchorPoint(ccp(0,0))
		            addlb:setPosition(ccp(10,cellHeight-35-addHeight))
		            addlb:setColor(G_ColorGreenNew)
		            bgSprite:addChild(addlb,1)
		        end

	            local rewardCount=SizeOfTable(rewards)

	            local function initRewards(parent,rewardPanelH)
		            if rewards then
	            		local iconSize=80
	            		local spaceW=20
	            		for k,item in pairs(rewards) do
		                    if item then
		                    	-- 检查tableview是否滑动
                                local function checkTvScroll()
                                    if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                                        return true
                                    else
                                        return false
                                    end
                                end
		                        local icon,scale=G_getItemIcon(item,iconSize,true,layerNum)--,checkTvScroll,self.tv)
		                        if icon then
		                            local px,py=30+(k-1)*(iconSize+spaceW),rewardPanelH*0.5
		                            icon:setPosition(px,py)
		                            icon:setAnchorPoint(ccp(0,0.5))
		                            icon:setTouchPriority(-(layerNum-1)*20-3)
		                            icon:setIsSallow(false)
		                            parent:addChild(icon,1)
		                            if item.type=="h" and item.eType=="h" then
		                            elseif item.type=="am" and item.key~="exp" then
		                            else
	                            	  	local lb=GetTTFLabel("x"..FormatNumber(item.num),20)
			                            lb:setAnchorPoint(ccp(1,0))
			                            lb:setPosition(ccp(icon:getContentSize().width-5,5))
			                            icon:addChild(lb,1)
			                            lb:setScale(1/scale)
		                            end      
		                        end
		                    end
		            	end
		            end
	            end
	            if scrollFlag==true then
	            	local isTvMoved=false
	            	local function eventHandler(handler,fn,index,cel)
					    if fn=="numberOfCellsInTableView" then     
					        return 1
					    elseif fn=="tableCellSizeForIndex" then
					        local tmpSize
					        tmpSize=CCSizeMake(rewardCount*130,cellHeight-50-addHeight)
					        return  tmpSize
					    elseif fn=="tableCellAtIndex" then
					        local cell=CCTableViewCell:new()
					        cell:autorelease()
							initRewards(cell,cellHeight-50-addHeight,true,idx+1)
					        return cell
					    elseif fn=="ccTouchBegan" then
					        isTvMoved=false
					        return true
					    elseif fn=="ccTouchMoved" then
					        isTvMoved=true
					    elseif fn=="ccTouchEnded"  then
					       
					    end
					end
            	    local function callback( ... )
				        return eventHandler(...)
				    end
				    local hd=LuaEventHandler:createHandler(callback)
				    local rewardTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(bgSprite:getContentSize().width-20,cellHeight-50-addHeight),nil)
				    rewardTv:setPosition(ccp(10,10))
				    rewardTv:setTableViewTouchPriority(-(layerNum-1)*20-4)
				    bgSprite:addChild(rewardTv,2)
				    rewardTv:setMaxDisToBottomOrTop(120)
				else
					initRewards(bgSprite,(cellHeight-40-addHeight))
	            end
            end
            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-2)
    self.tv:setPosition(ccp(0,10))
    bgSp:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)

	local minSy=150
    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	topBg:setTouchPriority(-(layerNum-1)*20-5)
	local rect=CCSizeMake(G_VisibleSizeWidth,120+minSy)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setAnchorPoint(ccp(0,0))
	topBg:setPosition(ccp(-20,size.height-60))
	self.bgLayer:addChild(topBg,2)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	bottomBg:setTouchPriority(-(layerNum-1)*20-5)
	local rect=CCSizeMake(G_VisibleSizeWidth,150+minSy)
	bottomBg:setContentSize(rect)
	bottomBg:setOpacity(0)
	bottomBg:setAnchorPoint(ccp(0,0))
	bottomBg:setPosition(ccp(0,-minSy))
	dialogBg:addChild(bottomBg)


	local rightBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	rightBg:setTouchPriority(-(layerNum-1)*20-5)
	rightBg:setContentSize(CCSizeMake((G_VisibleSizeWidth-size.width)/2,size.height))
	rightBg:setOpacity(0)
	rightBg:setAnchorPoint(ccp(0,0))
	rightBg:setPosition(ccp(size.width,0))
	-- rightBg:setIsSallow(false) -- 点击事件透下去
	self.bgLayer:addChild(rightBg,4)

    local leftBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
	leftBg:setTouchPriority(-(layerNum-1)*20-5)
	leftBg:setContentSize(CCSizeMake((G_VisibleSizeWidth-size.width)/2,size.height))
	leftBg:setOpacity(0)
	leftBg:setAnchorPoint(ccp(1,0))
	leftBg:setPosition(ccp(0,0))
	dialogBg:addChild(leftBg,5)
    
    --确定
    local function cancleHandler()
         PlayEffect(audioCfg.mouseClick)
         if callBackHandler~=nil then
            callBackHandler()
         end
         self:close()
    end

    local sureItem=GetButtonItem6("newUI_btn5.png",cancleHandler,getlocal("ok"),22)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(size.width/2,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-6);
    dialogBg:addChild(sureMenu)
    
    local function touchLuaSpr()
         
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end