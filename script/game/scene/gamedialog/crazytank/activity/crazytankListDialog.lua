--[[
	寻宝里的列表
]]

local crazytankListDialog = class("crazytankListDialog", smallDialog:new())


function crazytankListDialog:ctor(layerNum, getTb)

    self.layerNum=layerNum
    self.awardTb = getTb
    self.wholeBgSp=nil
    self.dialogWidth=nil
    self.dialogHeight=nil
    self.isTouch=nil
    self.bgLayer=nil
    self.bgSize=nil
    self.dialogLayer=nil
    self.newPicTb=nil

    base:addNeedRefresh(self)

    self.dialogWidth=485
    self.dialogHeight = 607

    if self.awardTb and self.awardTb[1] and self.awardTb[1] == "crazytankDlbz" then

    elseif self.awardTb and self.awardTb[1] and self.awardTb[1] == "dlbz" then
        self.dialogHeight = 440
        self.dialogWidth = 546
    end

    self.isTouch=nil
    local addW = 110
    local addH = 130
    local function nilFunc()
    end
    local function closeCall( )
        if self.awardTb[5] and type(self.awardTb[5]) == "function" then
            self.awardTb[5]()
        end

        return self:close()
    end

    local titleStr   = self.awardTb and self.awardTb[2] or getlocal("fullGoalAward")
    local titleColor = nil
    local useClose   = true

   	local titleCfg = {titleStr}
    self.bgLayer, self.titleLb, self.closeBtn = G_CreateCrazytank_SmallDialog3(CCSizeMake(self.dialogWidth,self.dialogHeight),titleCfg, closeCall, self.layerNum ,{addBlackBg = true})
    self.dialogLayer=CCLayer:create()
    self:show()
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    if self.awardTb then
    	if self.awardTb[1] and self.awardTb[1] == "crazytankDlbz" then
    		self:aboutCrazytankDlbzSeeCall()
        elseif self.awardTb[1] and self.awardTb[1] == "dlbz" then
            self:aboutDlbzCall()
            self.titleLb:setPositionY(10000000)
            self.closeBtn:setPositionX(10000000)
    	end

    end

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))


    if self.awardTb[1] and self.awardTb[1] == "crazytankDlbz" then
        if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 183 then
            crazyTankGuideMgr:setGuideStepField(184, nil)
            crazyTankGuideMgr:setGuideStepField(185, self.closeBtn)
            crazyTankGuideMgr:toNextStep()
        end
    end
end



function crazytankListDialog:dispose()
	base:removeFromNeedRefresh(self)
 
end

function crazytankListDialog:tick( )

end


function crazytankListDialog:aboutDlbzCall( )

    local strSize2,strSize3,strSize4 = 22,23,24
    if not G_isAsia() then
        strSize2,strSize3,strSize4 = 20,20,21
        if acDlbzVoApi and acDlbzVoApi:getVersion() == 4 then
            strSize2 = strSize2 - 10
            strSize3 = strSize3 - 10
            strSize4 = strSize4 - 5
        end
    end

    local womanSp = CCSprite:createWithSpriteFrameName("crazytank_dlbzRewardBg.png")
    womanSp:setAnchorPoint(ccp(0.5, 0))
    womanSp:setPosition(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 63)
    self.bgLayer:addChild(womanSp,9)
    womanSp:setScale(1.18)
    G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer) -26), getlocal("hide_chest"), G_getLS(30,26), {anchorCcp = Anchor.MiddleCenter,childNum = 12,fColor = ccc3(0,0,0)})


    local awardBgWidth = self.bgLayer:getContentSize().width
    local usePosx = self.bgLayer:getContentSize().width * 0.35
    local useHeight = self.bgLayer:getContentSize().height
    local rightWidth = awardBgWidth - usePosx

    local rewardBg = G_addScale9Sp2(self.bgLayer, ccp(awardBgWidth/2, useHeight - 205), "crazytank_newUIBg22.png", CCRect(10, 10, 1, 1), CCSizeMake(awardBgWidth - 50, useHeight - 170), {anchorCcp = ccp(0.5,0.5),childNum = 0})
    
    local upTip = GetTTFLabelWrap(self.awardTb[3],strSize3,CCSize(awardBgWidth - 80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    upTip:setAnchorPoint(ccp(0.5,1))
    upTip:setPosition(ccp(G_getW(rewardBg)/2,G_getH(rewardBg) - 20))
    rewardBg:addChild(upTip) 

    local useIconSize = 100
    local awardIcon , scale = G_getItemIcon(self.awardTb[4],useIconSize,false,self.layerNum)
    rewardBg:addChild(awardIcon)
    awardIcon:setAnchorPoint(ccp(1,0))
    awardIcon:setPosition(180,30)

    local titleLb=GetTTFLabelWrap(self.awardTb[4].name,strSize4,CCSizeMake(G_getW(rewardBg) - 240,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-bold")
    titleLb:setAnchorPoint(ccp(0,1))
    titleLb:setPosition(ccp(200,30+useIconSize))
    rewardBg:addChild(titleLb,1)

    local awardNum = GetTTFLabel("x"..FormatNumber(self.awardTb[4].num),22)
    awardNum:setAnchorPoint(ccp(1,0))
    awardNum:setPosition(180 - 10,33)
    rewardBg:addChild(awardNum)

    local descStr2 = G_formatStr(self.awardTb[4])--self.awardTb[4].type == "p" and getlocal(self.awardTb[4].desc) or self.awardTb[4].desc

    local awardDesc = GetTTFLabelWrap(descStr2,strSize2,CCSizeMake(G_getW(rewardBg) - 240,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    awardDesc:setAnchorPoint(ccp(0,0))
    awardDesc:setPosition(200,30)
    rewardBg:addChild(awardDesc)

    local function closeCall()
        self:close()
        self.awardTb[5]()
    end
    local sureItem=GetButtonItem("crazytank_newBtn2.png","crazytank_newBtn2.png","crazytank_newBtn2.png",closeCall,nil,getlocal("confirm"),34,11)
    sureItem:setAnchorPoint(ccp(0.5,1))
    sureItem:setScale(1)
    local sureBtn=CCMenu:createWithItem(sureItem)
    sureBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    sureBtn:setPosition(self.dialogWidth * 0.5,85)
    self.bgLayer:addChild(sureBtn)
    sureItem:getChildByTag(11):setColor(ccc3(0,0,0))
end

function crazytankListDialog:aboutCrazytankDlbzSeeCall( )
    local descStr = GetTTFLabelWrap(self.awardTb[3],22,CCSize(self.dialogWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
    descStr:setAnchorPoint(ccp(0.5,0.5))
    descStr:setColor(G_ColorYellowPro)
    descStr:setPosition(ccp(self.dialogWidth * 0.5, self.dialogHeight - 65))
    self.bgLayer:addChild(descStr) 

    local tvWidth,tvHeight = 458, self.dialogHeight - 110
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("crazytank_newUIBg5.png",CCRect(40,40,2,2),function() end)
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setContentSize(CCSizeMake(tvWidth,tvHeight))
    tvBg:setPosition(ccp(self.dialogWidth*0.5,20))
    self.bgLayer:addChild(tvBg) 
    local cellHeight = 105
    local strSize2 = G_isAsia() and 20 or 18

    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return self.awardTb[4]
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(tvWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            
            G_addSp3(cell, ccp(tvWidth /2 , cellHeight/2 ), "creazytank_preview_cellbg.png",{ anchorCcp = ccp(0.5, 0.5)}  )

            local awardTb,needNum = crazytankVoApi:getExtraRewardToShow(self.awardTb[4] - idx)

            local titleLb = GetTTFLabel(awardTb.name,strSize2,true)
            titleLb:setAnchorPoint(ccp(0,0.5))
            titleLb:setPosition(16, cellHeight - 16)
            cell:addChild(titleLb)

            local function callback( )
                return true-- G_showNewPropInfo(self.layerNum+1,true,nil,nil,awardTb,nil,nil,nil)
            end

            local icon,scale = G_getItemIcon(awardTb,70,true,self.layerNum,callback,nil)
            icon:setTouchPriority(-(self.layerNum-1)*20-4)
            cell:addChild(icon)
            icon:setAnchorPoint(ccp(0,1))
            icon:setPosition(16,cellHeight - 35)

            local numLb = GetTTFLabel("x" .. FormatNumber(awardTb.num),20)
            numLb:setAnchorPoint(ccp(0,0))
            icon:addChild(numLb,4)
            numLb:setPosition(5, 5)
            numLb:setScale(1/scale)

            local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
            numBg:setAnchorPoint(ccp(0,0))
            numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-5))
            numBg:setPosition(ccp(5,5))
            numBg:setOpacity(150)
            icon:addChild(numBg,3)


            -- local descStr2 = G_formatStr(awardTb)
            -- local descLb = GetTTFLabelWrap(descStr2,strSize2 - 3,CCSizeMake(240,0),kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
            -- descLb:setAnchorPoint(ccp(0,1))
            -- descLb:setPosition(100,cellHeight - 50)
            -- cell:addChild(descLb)

   
            local canGetStr = needNum < 1 and getlocal("activity_vipAction_had") or getlocal("activity_dlbz_snatchCanget",{needNum})
            local canGetLb = GetTTFLabelWrap(canGetStr,strSize2-3,CCSizeMake(140,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            canGetLb:setPosition(tvWidth - 75,cellHeight * 0.35)
            canGetLb:setAnchorPoint(ccp(0.5,0.5))
            cell:addChild(canGetLb)


            return cell
        end
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth, tvHeight - 4),nil)
    tableView:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tableView:setPosition(0, 2)
    tvBg:addChild(tableView,2)
    tableView:setMaxDisToBottomOrTop(120)
    self.tv = tableView

end

return crazytankListDialog