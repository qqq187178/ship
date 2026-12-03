acAnniversaryTab1=commonDialog:new()

function acAnniversaryTab1:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self

	return nc
end	

function acAnniversaryTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acAnniversaryTab1:updateUI()
	local acVo = acAnniversaryVoApi:getAcVo()
	if acVo ~= nil then
		if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
		  if self ~= nil then
		    self:close()
		  end
		elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
		  local recordPoint = self.tv:getRecordPoint()
		  self.tv:reloadData()
		  self.tv:recoverToRecordPoint(recordPoint)
		end
	end
end

function acAnniversaryTab1:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self.tv=nil
end

function acAnniversaryTab1:initTableView()
    local titleW = G_VisibleSizeWidth - 20

    local backSprie =CCSprite:createWithSpriteFrameName("acsuperEquipOff_bkg.jpg")
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 160))
    self.bgLayer:addChild(backSprie)

    for i=1,7 do
        local iconStr=""
        if (3+i)<10 then
            iconStr = "anniversary_prop401"..(3+i)..".png"
        else
            iconStr = "anniversary_prop4020.png"
        end
        print(iconStr)
        local sp =CCSprite:createWithSpriteFrameName(iconStr)
        sp:setAnchorPoint(ccp(0,1))
        if i>4 then
            sp:setPosition(ccp(-15+60*(i-4), backSprie:getPositionY()-120))
        else
            sp:setPosition(ccp(-35+60*i, backSprie:getPositionY()-70))
        end
        sp:setScale(0.6)
        self.bgLayer:addChild(sp)

    end

    local titileH = backSprie:getContentSize().height
    local function touch(tag,object)
        local sd=smallDialog:new()
        local labelTab={" ",getlocal("activity_anniversary_tab1_info4"),getlocal("activity_anniversary_tab1_info3"),getlocal("activity_anniversary_tab1_info2")," ",getlocal("activity_anniversary_tab1_info1")," "}
        local colorTab={nil,nil,nil,nil,nil,nil}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(600,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,labelTab,25,colorTab,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setScale(0.9)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 90, titileH - 80))
    backSprie:addChild(menuDesc,1)


    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW * 0.7, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acAnniversaryVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(titleW * 0.7, titileH - 50)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-350,140),getlocal("activity_anniversary_tab1_desc"),24,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0.5))
    desLabel:setPosition(ccp(300, titileH/2-100))
    backSprie:addChild(desLabel,5)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight-430),nil)
    self.bgLayer:addChild(self.tv)
    self.tv:setPosition(ccp(10,30))
    self.tv:setAnchorPoint(ccp(0,0))
    self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(120)
end

function acAnniversaryTab1:eventHandler(handler,fn,idx,cel)
    local cellW = G_VisibleSizeWidth - 40
    local cellH = 160
    local exchangeList = acAnniversaryVoApi:getExchageList()
    if idx==0 then
        cellH = 250
    end
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(exchangeList)
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(cellW, cellH)--120
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick(hd,fn,idx)
        end
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscItemBg.png",CCRect(40, 70, 10, 10),cellClick)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, cellH-5))--116
        backSprie:setAnchorPoint(ccp(0,0))
        backSprie:setPosition(ccp(10,4))
        cell:addChild(backSprie)

        local str1 = getlocal("activity_anniversary_tab1_stl")
        local str2 = getlocal("activity_anniversary_tab1_st"..(idx+1))
        local str3 = getlocal("activity_anniversary_tab1_str")
        AddChildColorLab(20, backSprie:getContentSize().height-5, cell, {str1,str2,str3}, {G_ColorWhite,G_ColorYellow,G_ColorWhite},{25,25,25})

        local exchangeItem = exchangeList[idx+1]
        local costItem = FormatItem(exchangeItem.price,nil,true)
        local iconSize=80
        local canDraw = true
        for k,v in pairs(costItem) do
            local icon,iconScale=G_getItemIcon(v,iconSize,true,self.layerNum+1,nil,self.tv)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0,0.5))

            if idx==0 then
                icon:setPosition(20+(k-1)*(iconSize+10),cellH/2+30)
                if k>4 then
                    icon:setPosition(20+(k-5)*(iconSize+10),cellH/2-60)
                end
            else
                icon:setPosition(20+(k-1)*(iconSize+10),cellH/2-20)
            end
            cell:addChild(icon)

            local function nilFun()
            end
            local numBkg =LuaCCScale9Sprite:createWithSpriteFrameName("anniversary_tab1_numbkg.png",CCRect(10,10,1,1),nilFun)
            numBkg:setContentSize(CCSizeMake(50,30))--116
            numBkg:setAnchorPoint(ccp(1,0))
            numBkg:setPosition(icon:getContentSize().width,0)
            icon:addChild(numBkg)

            local hasNum = bagVoApi:getItemNumId(v.id)
            local num=GetTTFLabel(hasNum.."/"..FormatNumber(v.num),20/iconScale)
            num:setAnchorPoint(ccp(1,0))
            num:setPosition(icon:getContentSize().width-2,2)
            icon:addChild(num)

            if hasNum<v.num then
                canDraw = false
                icon:setColor(G_ColorGray)
            else
                icon:setColor(G_ColorWhite)
            end
        end

        local denghaoSp =CCSprite:createWithSpriteFrameName("anniversary_tab1_denghao.png")
        denghaoSp:setAnchorPoint(ccp(0,0.5))
        denghaoSp:setPosition(ccp(cellW-200, cellH*0.5-20))
        cell:addChild(denghaoSp)

        local btnStr
        local curDrawNum = acAnniversaryVoApi:getExchageCurDrawNumTab1ById(exchangeItem.id)
        local maxNum = exchangeItem.maxLimit
        local function clkHandler(idx)
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end

                local reward = FormatItem(exchangeList[idx+1].reward,nil,true)
                local btnStr = getlocal("confirm")
                local function nilFun()
                end
                local callFun=nilFun
                local function callFun2()
                    local function onRequestEnd(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                           if sData.data.reward then
                                local award=FormatItem(sData.data.reward) or {}
                                -- for k,v in pairs(award) do
                                --     G_addPlayerAward(v.type,v.key,v.id,v.num)
                                -- end
                                G_showRewardTip(award,true)
                            end
                            if sData.data.anniversary then
                                acAnniversaryVoApi:updata(sData.data.anniversary)
                                self:updateUI()
                            end
                        end
                    end
                    socketHelper:anniversaryReq(1,exchangeItem.id,onRequestEnd)
                end
                if curDrawNum<maxNum and canDraw then
                    btnStr = getlocal("code_gift")
                    callFun = callFun2
                end
                acAnniversaryVoApi:showSmallDialog(true,true,self.layerNum+1,getlocal("activity_anniversary_tab1_award_title"),"TankInforPanel.png",CCSizeMake(500,570),CCRect(130, 50, 1, 1),reward,false,btnStr,callFun)
            end
        end
        
        local btnIcon
        if curDrawNum<maxNum then
            btnIcon = "anniversary_noOpenAward.png"
        else
            btnIcon = "anniversary_openAward.png"
        end

        local btnx = cellW-60
        local btny = cellH*0.5
        local purItem=GetButtonItem(btnIcon,btnIcon,btnIcon,clkHandler,idx,"",25)
        local denghaoBtn=CCMenu:createWithItem(purItem)
        denghaoBtn:setAnchorPoint(ccp(0.5,0.5))
        denghaoBtn:setPosition(ccp(btnx, btny))
        denghaoBtn:setTouchPriority(-(self.layerNum-1) * 20 - 2)
        cell:addChild(denghaoBtn)

        if curDrawNum>=maxNum then
            purItem:setEnabled(false)
        else
            purItem:setEnabled(true)
        end

        if curDrawNum<maxNum and canDraw then
            local time = 0.14
            local rotate1=CCRotateTo:create(time, 30)
            local rotate2=CCRotateTo:create(time, -30)
            local rotate3=CCRotateTo:create(time, 20)
            local rotate4=CCRotateTo:create(time, -20)
            local rotate5=CCRotateTo:create(time, 0)

            local delay=CCDelayTime:create(1)
            local acArr=CCArray:create()
            acArr:addObject(rotate1)
            acArr:addObject(rotate2)
            acArr:addObject(rotate3)
            acArr:addObject(rotate4)
            acArr:addObject(rotate5)
            acArr:addObject(delay)
            local seq=CCSequence:create(acArr)
            local repeatForever=CCRepeatForever:create(seq)
            purItem:runAction(repeatForever)
        end

        local function nilFun()
        end
        local sy = btny-purItem:getContentSize().height*0.5-10
        local numBkg =LuaCCScale9Sprite:createWithSpriteFrameName("anniversary_tab1_numbkg.png",CCRect(10,10,1,1),nilFun)
        numBkg:setContentSize(CCSizeMake(60,30))--116
        numBkg:setAnchorPoint(ccp(0.5,0))
        numBkg:setPosition(btnx,sy)
        cell:addChild(numBkg)

        local num=GetTTFLabel(curDrawNum.."/"..maxNum,25)
        num:setAnchorPoint(ccp(0.5,0))
        num:setPosition(btnx,sy)
        cell:addChild(num)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

