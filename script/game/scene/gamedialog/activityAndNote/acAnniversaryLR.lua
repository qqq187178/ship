acAnniversaryLR={}

function acAnniversaryLR:new(page,layerNum,height)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.bgLayer=nil

	self.page = page
	self.width = G_VisibleSizeWidth-80
	self.height = height
    self.layerNum=layerNum
	return nc
end

function acAnniversaryLR:init()
	self.bgLayer=CCLayer:create()
    local function getIsScrolled()
        return false
    end
    self.bgLayer.getIsScrolled = getIsScrolled
	
	local function nilFun()
    end
    local bkgH = 50
    bkg3 = LuaCCScale9Sprite:createWithSpriteFrameName("anniversary_tab2_img2.png",CCRect(10, 10, 1, 1),nilFun);
    local rect=CCSizeMake(self.width*0.6,bkgH)
    bkg3:setContentSize(rect)
    bkg3:setAnchorPoint(ccp(0.5,0))
    bkg3:setPosition(ccp(self.width*0.5, self.height-bkgH-20))
    self.bgLayer:addChild(bkg3);

    local color = ccc3(255, 233, 185)
    local payData = acAnniversaryVoApi:getTabAwardTitleList()
    local titleNum = 0
    if payData[self.page] then
        titleNum = payData[self.page][1]
    end
    local titleStr = titleNum
    local contentStr = ""

    if self.page==1 then
        titleStr = FormatTime1(titleStr)
    elseif self.page==2 then
        if titleStr==0 then
            titleStr = getlocal("activity_anniversary_tab2_no_team")
            contentStr = getlocal("activity_anniversary_tab2_no_team_des")
        else
            if payData[self.page] and payData[self.page][2] then
                titleNum = payData[self.page][2]
            end
            titleStr = FormatTime1(titleStr)
        end
    elseif self.page==3 then
        titleStr = FormatNumber(titleStr)
    elseif self.page==4 then
        if titleStr==0 then
            titleStr = getlocal("activity_anniversary_tab2_no_friend")
            contentStr = getlocal("activity_anniversary_tab2_no_friend_des")
        else
            --titleStr = FormatTime1(titleStr)
        end
    elseif self.page==5 then
        titleStr = FormatTime2(titleStr)
    end

    if contentStr=="" then
        local strList = {}
        if payData[self.page] and payData[self.page][2] then
            strList = {titleStr,payData[self.page][2]}
        else
            strList = {titleStr}
        end
        contentStr = getlocal("activity_anniversary_tab2_awardDesc"..self.page,strList)
    end

    local titleLb = GetTTFLabel(titleStr,35)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(bkg3:getContentSize().width*0.5, bkg3:getContentSize().height*0.5))
    titleLb:setColor(color)
    bkg3:addChild(titleLb)

    local addH = 100
    local addIconH = 30
    if G_isIphone5()==false and G_isIphoneX() == false then
        addH = 0
        addIconH = 0
    end

    local descLb = G_LabelTableView(CCSizeMake(self.width-80,90+addH),contentStr,25,kCCTextAlignmentLeft,color)
    descLb:setAnchorPoint(ccp(0,1))
    descLb:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    descLb:setPosition(ccp(40, bkg3:getPositionY()-bkg3:getContentSize().height-60-addH))
    self.bgLayer:addChild(descLb)

    local awardData = acAnniversaryVoApi:getTabAwardList()[self.page].reward
    local costItem = FormatItem(awardData,nil,true)
    local iconSize=80
    local sx = self.width*0.5-SizeOfTable(costItem)*(iconSize+20)*0.5+15
    for k,v in pairs(costItem) do
        local icon,iconScale=G_getItemIcon(v,iconSize,true,self.layerNum+1,nil,self.bgLayer)
        icon:setTouchPriority(-(self.layerNum-1)*20-3)
        icon:setAnchorPoint(ccp(0,0))
        icon:setPosition(sx+(k-1)*(iconSize+20),100+addIconH)
        self.bgLayer:addChild(icon)

        local num=GetTTFLabel("x"..FormatNumber(v.num),20/iconScale)
        num:setAnchorPoint(ccp(1,0))
        num:setPosition(icon:getContentSize().width-10,5)
        icon:addChild(num)
    end

	local function onceBlessHandler(idx)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function payHandler(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                 if sData.data.reward then
                    local award=FormatItem(sData.data.reward) or {}
                    for k,v in pairs(award) do
                        G_addPlayerAward(v.type,v.key,v.id,v.num)
                    end
                    G_showRewardTip(award,true)
                    self.drawBtn:setVisible(false)
                    self.drawBtn2:setVisible(true)
                end
                if sData.data.anniversary then
                    acAnniversaryVoApi:updata(sData.data.anniversary)
                end
            end
        end
        socketHelper:anniversaryReq(2,idx,payHandler)
    end
    local drawBtn=GetButtonItem("anniversary_tab2_btn.png","anniversary_tab2_btn.png","anniversary_tab2_btn.png",onceBlessHandler,self.page,getlocal("daily_scene_get"),25,11)
    drawBtn:setAnchorPoint(ccp(0.5,0))
    local onceBlessMenu=CCMenu:createWithItem(drawBtn)
    onceBlessMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    onceBlessMenu:setPosition(ccp(self.width*0.5, 20))
    self.bgLayer:addChild(onceBlessMenu)
    self.drawBtn = drawBtn

    local function nilFun()
    end
    local drawBtn2=GetButtonItem("anniversary_tab2_btn1.png","anniversary_tab2_btn1.png","anniversary_tab2_btn1.png",nilFun,nil,getlocal("activity_hadReward"),25,22)
    drawBtn2:setAnchorPoint(ccp(0.5,0))
    local onceBlessMenu2=CCMenu:createWithItem(drawBtn2)
    onceBlessMenu2:setPosition(ccp(self.width*0.5, 20))
    self.bgLayer:addChild(onceBlessMenu2)
    self.drawBtn2 = drawBtn2

    local drawNum = acAnniversaryVoApi:getTab2AwardDrawList(self.page)
    if drawNum>0 then
        drawBtn:setVisible(false)
        drawBtn2:setVisible(true)
    else
        drawBtn:setVisible(true)
        drawBtn2:setVisible(false)
    end

	return self.bgLayer
end