acCjyxSmallDialog=smallDialog:new()

function acCjyxSmallDialog:new()
	local nc={
        tickIndex=0,
        cellInitIndex=0,
        isOneByOne=false,
        layerNum=0,
        cellTb=nil,
    }
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acCjyxSmallDialog:showLogDialog(bgSrc,size,inRect,title,loglist,isuseami,layerNum,callBackHandler,scrollEnable,recordNum,isOneByOne)
  	local sd=acCjyxSmallDialog:new()
	sd:initLogDialog(bgSrc,size,inRect,title,loglist,isuseami,layerNum,callBackHandler,scrollEnable,recordNum,isOneByOne)
end

function acCjyxSmallDialog:initLogDialog(bgSrc,size,inRect,title,loglist,isuseami,layerNum,callBackHandler,scrollEnable,recordNum,isOneByOne)
    self.isTouch=istouch
    self.isUseAmi=isuseami
    self.layerNum=layerNum
    self.isOneByOne=isOneByOne or false
    self.loglist=loglist or {}
    local function touchHander()   
    end
    local dialogBg=LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()
    local recordCount=recordNum or 15
    local scrollFlag=scrollEnable or false
    local function touchDialog()
    end
  	self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self:userHandler()

    if title then
    	local titleStr=title[1]
    	local color=title[2] or G_ColorWhite
    	local tsize=title[3] or 28
    	if titleStr then
		    local titleLb=GetTTFLabelWrap(titleStr,tsize,CCSizeMake(size.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
		    titleLb:setPosition(ccp(size.width/2,size.height-50))
		    titleLb:setColor(color)
		    self.bgLayer:addChild(titleLb)
    	end
    end
    local txtSize=25
    local noticeLb=GetTTFLabelWrap(getlocal("activity_xinchunhongbao_repordMax",{recordCount}),txtSize,CCSizeMake(size.width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    noticeLb:setAnchorPoint(ccp(0.5,0.5))
    noticeLb:setPosition(ccp(size.width/2,123))
    noticeLb:setColor(G_ColorRed)
    self.bgLayer:addChild(noticeLb)

    local tvWidth=size.width-40
    local tvHeight=size.height-240
    self.cellWidth=tvWidth
    self.cellHeightTb={}
    self.titleW=size.width-220
    self.propSize=70
    self.spaceX=10
    self.spaceY=10
    self.num=4
    self.cellNum=SizeOfTable(self.loglist)

    base:addNeedRefresh(self)
    self.cellTb={}
    local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return self.cellNum
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(self.cellWidth,self:getCellHeight(idx+1))
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            if isOneByOne and isOneByOne==true then
                self.cellTb[idx+1]=cell
                if idx==0 then
                    cellSp=self:getCell(idx+1)
                    cell:addChild(cellSp)
                end
            else
                local cellSp=self:getCell(idx+1)
                cell:addChild(cellSp)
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
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,size.height-90-tvHeight))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)
    if self.tv then
        self.refreshData.tableView=self.tv
    end
    
    --确定
    local function cancleHandler()
         PlayEffect(audioCfg.mouseClick)
         if callBackHandler~=nil then
            callBackHandler()
         end
         self:close()
    end

    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",cancleHandler,2,getlocal("ok"),25)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(size.width/2,60))
    sureMenu:setTouchPriority(-(layerNum-1)*20-4);
    dialogBg:addChild(sureMenu)
    
    local function touchLuaSpr()
         
    end
    local touchDialogBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    self:addForbidSp(self.bgLayer,size,layerNum,nil,nil,true)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function acCjyxSmallDialog:getCellHeight(idx)
    if self.cellHeightTb==nil then
        self.cellHeightTb={}
    end
    if self.cellHeightTb[idx]==nil then
        local height=0
        local log=self.loglist[idx]
        local titleStr=log.title[1] or ""
        local color=log.title[2] or G_ColorWhite
        local tsize=log.title[3] or 25
        local append=log.append
        local subW=self.titleW
        local appendW=0
        local appendLb
        if append then
            subW=self.titleW*0.5
            appendW=self.titleW*0.5
            local astr=append[1] or ""
            local atsize=append[3] or 25
            appendLb=GetTTFLabelWrap(astr,atsize,CCSizeMake(appendW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        end
        local subTitleLb=GetTTFLabelWrap(titleStr,tsize,CCSizeMake(subW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        subTitleLb:setColor(color)
        local h1=subTitleLb:getContentSize().height
        height=h1            
        if appendLb then
            local h2=appendLb:getContentSize().height
            if h2>height then
                height=h2
            end
        end
        height=height+20
        local content=log.content
        local num=self.num
        for k,item in pairs(content) do
            local rewardlist=item[1] --每一项的奖励
            local count=SizeOfTable(rewardlist)
            if count%num>0 then
                count=math.floor(count/num)+1
            else
                count=math.floor(count/num)
            end
            height=height+count*self.propSize+(count-1)*self.spaceY
        end
        local itemCount=SizeOfTable(content)
        height=height+(itemCount-1)*20+20
        self.cellHeightTb[idx]=height+20
    end
    return self.cellHeightTb[idx]
end

function acCjyxSmallDialog:getCell(idx)
    local cellWidth=self.cellWidth
    local cellHeight=self:getCellHeight(idx)
    local propSize=self.propSize

    local cellSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    cellSp:setContentSize(CCSizeMake(cellWidth,cellHeight))
    cellSp:setAnchorPoint(ccp(0,0))
    cellSp:setPosition(0,0)
    local log=self.loglist[idx]
    if log then
        local content=log.content
        local ts=log.ts or base.serverTime
        local title=log.title
        local titleStr=title[1] or ""
        local colorCur=title[2] or G_ColorWhite
        local tsize=log.title[3] or 25
        local timeStr=G_getDataTimeStr(ts)
        local append=log.append
        local titleW=self.titleW
        local subW=titleW
        local appendW=0
        local appendLb
        if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw" and G_getCurChoseLanguage() ~="ja" and G_getCurChoseLanguage() ~="ko" then
            tsize = 21
        end
        if append then
            subW=titleW*0.5
            appendW=titleW*0.5
            local astr=append[1] or ""
            local acolor=append[2] or G_ColorWhite
            local atsize=append[3] or 25
            appendLb=GetTTFLabelWrap(astr,atsize,CCSizeMake(appendW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            appendLb:setColor(acolor)
        end
        local titleLb=GetTTFLabelWrap(titleStr,tsize,CCSizeMake(subW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        titleLb:setColor(colorCur)
        local h1=titleLb:getContentSize().height
        local bgHeight=h1
        if appendLb then
            local h2=appendLb:getContentSize().height
            if h2>bgHeight then
                bgHeight=h2
            end
        end
        bgHeight=bgHeight+20
        if bgHeight<50 then
            bgHeight=50
        end
        local function bgClick()
        end
        local titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("RechargeBg.png",CCRect(20, 20, 10, 10),bgClick)
        titleBg:setContentSize(CCSizeMake(cellWidth,bgHeight))
        titleBg:setAnchorPoint(ccp(0,1))
        titleBg:setPosition(ccp(0,cellHeight))
        -- titleBg:setScaleY(bgHeight/titleBg:getContentSize().height)
        cellSp:addChild(titleBg,3)
        -- local titleBg2=LuaCCScale9Sprite:createWithSpriteFrameName("RechargeBg.png",CCRect(20, 20, 10, 10),bgClick)
        -- titleBg2:setContentSize(CCSizeMake(cellWidth,bgHeight))
        -- titleBg2:setAnchorPoint(ccp(0,1))
        -- titleBg2:setPosition(ccp(0,cellHeight))
        -- titleBg2:setScaleY(bgHeight/titleBg2:getContentSize().height)
        -- cellSp:addChild(titleBg2,2)
        titleLb:setAnchorPoint(ccp(0,0.5))
        titleLb:setPosition(ccp(10,bgHeight/2))
        titleBg:addChild(titleLb,1)
        if appendLb then
            appendLb:setAnchorPoint(ccp(0,0.5))
            appendLb:setPosition(titleLb:getPositionX()+titleLb:getContentSize().width+10,bgHeight/2)
            titleBg:addChild(appendLb,1)
        end
        local posY=cellHeight-bgHeight
        local timeLb=GetTTFLabel(timeStr,22)
        timeLb:setAnchorPoint(ccp(1,0.5))
        timeLb:setPosition(ccp(cellWidth-20,bgHeight/2))
        titleBg:addChild(timeLb,1)

        -- local function nilfunc()
        -- end
        -- local detailBg=LuaCCScale9Sprite:createWithSpriteFrameName("giftBox.png",CCRect(20,20,1,1),nilfunc)
        -- detailBg:setContentSize(CCSizeMake(cellWidth,cellHeight-bgHeight+10))
        -- detailBg:setAnchorPoint(ccp(0.5,1))
        -- detailBg:setPosition(cellWidth/2,posY+20)
        -- cellSp:addChild(detailBg)
        local itemCount=SizeOfTable(content)
        posY=posY-10
        for k,item in pairs(content) do
            local title=item[2] or ""
            local color=item[3] or G_ColorWhite
            local tsize=item[4] or 25
            local subTitleW=120
            local cnSubPosY = 30
            if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw" and G_getCurChoseLanguage() ~="ja" and G_getCurChoseLanguage() ~="ko" then
                tsize = 21
                cnSubPosY = 0
            elseif G_isIOS() == false and G_getCurChoseLanguage() =="ko" then
                subTitleW = 140
            end
            local subTitleLb=GetTTFLabelWrap(title,tsize,CCSizeMake(subTitleW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            subTitleLb:setAnchorPoint(ccp(0,1))
            subTitleLb:setPosition(ccp(10,posY-cnSubPosY))
            subTitleLb:setColor(color)
            cellSp:addChild(subTitleLb)
            local rewardlist=item[1] --每一项的奖励
            local firstPosX= title =="" and 10 or subTitleLb:getPositionX()+subTitleW+10
            local firstPosY=posY
            local count=0
            local num=self.num
            for k,reward in pairs(rewardlist) do
                local icon,scale=G_getItemIcon(reward,propSize,true,self.layerNum,nil,self.tv)
                if icon then
                    icon:setAnchorPoint(ccp(0,1))
                    icon:setPosition(firstPosX+((k-1)%num)*(propSize+self.spaceX),firstPosY-math.floor(((k-1)/num))*(propSize+self.spaceY))
                    icon:setTouchPriority(-(self.layerNum-1)*20-2)
                    icon:setIsSallow(false)
                    cellSp:addChild(icon,1)

                    local numLb=GetTTFLabel(FormatNumber(reward.num),23)
                    numLb:setAnchorPoint(ccp(1,0))
                    numLb:setScale(1/scale)
                    numLb:setPosition(ccp(icon:getContentSize().width-5,0))
                    icon:addChild(numLb,4)
                    -- local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
                    -- numBg:setAnchorPoint(ccp(1,0))
                    -- numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-5))
                    -- numBg:setPosition(ccp(icon:getContentSize().width-5,5))
                    -- numBg:setOpacity(150)
                    -- icon:addChild(numBg,3)
                    count=count+1 
                end
            end
            if count%num>0 then
                count=math.floor(count/num)+1
            else
                count=math.floor(count/num)
            end
            posY=posY-count*propSize-(count-1)*self.spaceY-5
            if k~=itemCount then
                local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
                lineSp:setAnchorPoint(ccp(0.5,1))
                lineSp:setScaleX((cellWidth-40)/lineSp:getContentSize().width)
                lineSp:setPosition(ccp(cellWidth/2,posY))
                cellSp:addChild(lineSp)
                posY=posY-10
            end
            posY=posY-5
        end
    end
    return cellSp
end

function acCjyxSmallDialog:fastTick()
    if self.isOneByOne==true and self.cellTb then
        self.tickIndex=self.tickIndex+1
        if(self.tickIndex%3==0)then
            self.cellInitIndex=self.cellInitIndex+1
            if(self.cellTb[self.cellInitIndex]) and self.cellInitIndex>1 then
                local cellSp=self:getCell(self.cellInitIndex)
                self.cellTb[self.cellInitIndex]:addChild(cellSp)
            end
        end
        if(self.cellInitIndex>=self.cellNum)then
            base:removeFromNeedRefresh(self)
        end
    end
end


function acCjyxSmallDialog:dispose()
    self.tickIndex=0
    self.cellInitIndex=0
    self.isOneByOne=false
    self.loglist=nil
    self.cellHeightTb=nil
    self.cellTb=nil
end