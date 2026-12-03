acBeerfestivalTab2=commonDialog:new()

function acBeerfestivalTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acBeerfestivalTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    self:updateUI()
    return self.bgLayer
end

function acBeerfestivalTab2:initTableView()
    local midH=0
    local midH2=0
    if G_isIphone5()==true or G_isIphoneX() == true then
        midH=30
        midH2=20
    end

    local vo=acBeerfestivalVoApi:getAcVo()
    local appear = acBeerfestivalVoApi:getAppear()

    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acBeerDay_bkg2.png",CCRect(50, 25, 1, 1),function()end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, 415+midH*3.5))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-170))
    self.bgLayer:addChild(backSprie,2)

    local maxNum=vo.maxNum
    local payCurNum=vo.payCurNum
    local canDrawNum=vo.canDrawNum
    local bkgW=backSprie:getContentSize().width
    local bkgH=backSprie:getContentSize().height
    local groupSelf
    local titleColor
    local titleSize
    if appear > 1 then
        groupSelf = CCSprite:createWithSpriteFrameName("common_bgTitle.png")
        groupSelf:setAnchorPoint(ccp(0.5,0))
        groupSelf:setPosition(ccp(bkgW*0.5, bkgH+10-groupSelf:getContentSize().height))
        groupSelf:setScaleX((bkgW+16)/groupSelf:getContentSize().width) 

        local addSp = CCSprite:createWithSpriteFrameName("acBeerDay_bkg2_v"..appear..".jpg")
        addSp:setAnchorPoint(ccp(0.5,1))
        addSp:setScaleX((bkgW+16)/addSp:getContentSize().width)
        addSp:setScaleY(groupSelf:getPositionY()/addSp:getContentSize().height)
        addSp:setPosition(ccp(bkgW*0.5,groupSelf:getPositionY()))
        backSprie:addChild(addSp) 

        titleSize = G_getLS(30,24)    
    else
        groupSelf = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
        groupSelf:setAnchorPoint(ccp(0.5,0))  
        groupSelf:setPosition(ccp(bkgW*0.5, bkgH-10-groupSelf:getContentSize().height))
        titleSize = 30
        titleColor = G_ColorYellowPro
    end
    backSprie:addChild(groupSelf)

    local titlelb = GetTTFLabel(getlocal("ac_beerfestival_lab1"),titleSize)
    titlelb:setAnchorPoint(ccp(0.5,0.5))
    if titleColor then
        titlelb:setColor(titleColor)
    end
    titlelb:setPosition(ccp(bkgW*0.5, groupSelf:getPositionY()+groupSelf:getContentSize().height*0.5))
    backSprie:addChild(titlelb,3)

    local descLb,desLabel = G_LabelTableView(CCSizeMake(bkgW-20,60),getlocal("ac_beerfestival_lab2",{maxNum}),25,kCCTextAlignmentCenter)
    descLb:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    descLb:setMaxDisToBottomOrTop(70)
    descLb:setPosition(ccp(10, titlelb:getPositionY()-80))
    backSprie:addChild(descLb,3)

    local percentStr=payCurNum.."/"..maxNum
    local per=(payCurNum/maxNum)*100
    if appear > 1 then
        -- descLb:setPositionY(titlelb:getPositionY()-60)
        if desLabel then
            desLabel:setColor(G_ColorYellow2)
        end
        local posY = descLb:getPositionY()-30-midH2
        local barBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
        barBgSp:setContentSize(CCSizeMake(499,barBgSp:getContentSize().height))
        barBgSp:setPosition(ccp(bkgW*0.5,posY))
        backSprie:addChild(barBgSp)

        AddProgramTimer(backSprie,ccp(bkgW*0.5,posY),11,12,percentStr,"sign_barYellow.png","sign_barYellow.png",13,1,1)
        self.timerSpriteLv=tolua.cast(backSprie:getChildByTag(11),"CCProgressTimer")
        self.progressLb=tolua.cast(self.timerSpriteLv:getChildByTag(12),"CCLabelTTF")
        self.progressLb:setPositionY(self.progressLb:getPositionY() + 20)
        local timerSpriteBg=tolua.cast(backSprie:getChildByTag(13),"CCSprite")
        timerSpriteBg:setVisible(false)


        self.lightSp = CCSprite:createWithSpriteFrameName("sign_light.png")
        self.lightSp:setAnchorPoint(ccp(0.5,0.5))
        backSprie:addChild(self.lightSp,2)
        self.lightSp:setPosition(bkgW*0.5-499*0.5+499*per*0.01,posY)
        if per <= 0 then
            self.lightSp:setVisible(false)
        end
    else
        AddProgramTimer(backSprie,ccp(bkgW*0.5,descLb:getPositionY()-30-midH2),11,12,percentStr,"player_barBgGreen.png","player_barGreen.png",13,1,1)
        self.timerSpriteLv=tolua.cast(backSprie:getChildByTag(11),"CCProgressTimer")
        self.progressLb=tolua.cast(self.timerSpriteLv:getChildByTag(12),"CCLabelTTF")
        local loadingBarBg = tolua.cast(backSprie:getChildByTag(13),"CCSprite")

        self.timerSpriteLv:setScaleX(1.6)
        self.progressLb:setScaleX(0.6)
        loadingBarBg:setScaleX(1.6)
        self.timerSpriteLv:setScaleY(1.3)
        self.progressLb:setScaleY(0.8)
        loadingBarBg:setScaleY(1.3)
    end


    local payRd=FormatItem(vo.payReward[1],true,true)
    local len=SizeOfTable(payRd)
    for k,v in pairs(payRd) do
        local icon,iconScale=G_getItemIcon(v,80,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,1))
        icon:setPosition(bkgW*0.5+(k-1)*85-(len-1)*85*0.5,descLb:getPositionY()-80-midH2*2)
        backSprie:addChild(icon)
        local numLb=GetTTFLabel("x"..v.num,25)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(icon:getContentSize().width-5,5)
        numLb:setScale(1/iconScale)
        icon:addChild(numLb)
    end

    local function touch(tag,object)
        vipVoApi:showRechargeDialog(self.layerNum+1)
    end
    local payBtn
    if appear > 1 then
        payBtn=GetButtonItem("common_by_btn.png","common_by_btnDown.png","common_by_btnDown.png",touch,nil,getlocal("recharge"),25,0)
    else
        payBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",touch,nil,getlocal("recharge"),25,0)
    end
    payBtn:setAnchorPoint(ccp(0.5,0))
    payBtn:setScale(0.8)
    local payMenu=CCMenu:createWithItem(payBtn)
    payMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    payMenu:setPosition(ccp(bkgW*0.25, 10+midH2))
    backSprie:addChild(payMenu)

    local function touch2(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.beerfestival then
                acBeerfestivalVoApi:updata(sData.data.beerfestival)
                
                local rewardTb={}
                for k,v in pairs(sData.data.reward) do
                    local reward=FormatItem(v)[1]
                    table.insert(rewardTb,reward)
                    G_addPlayerAward(reward.type,reward.key,reward.id,reward.num,nil,true)
                end
                G_showRewardTip(rewardTb,true)
                self:updateUI()
            end
        end
        socketHelper:beerfestival_getChargeReward(realSwitchSubTab)
    end
    local drawBtn
    if appear > 1 then
        drawBtn=GetButtonItem("common_bb_btn.png","common_bb_btnDown.png","common_bb_btnDown.png",touch2,2,getlocal("superEquipLimit_tab1_drawBtn"),25,101)
    else
        drawBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",touch2,2,getlocal("superEquipLimit_tab1_drawBtn"),25,101)
    end
    drawBtn:setAnchorPoint(ccp(0.5,0))
    drawBtn:setScale(0.8)
    local drawMenu=CCMenu:createWithItem(drawBtn)
    drawMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    drawMenu:setPosition(ccp(bkgW*0.75, 10+midH2))
    backSprie:addChild(drawMenu)
    self.drawBtn=drawBtn

    local drawLb = GetTTFLabel(canDrawNum,25)
    drawLb:setAnchorPoint(ccp(0.5,0))
    drawLb:setPosition(ccp(bkgW*0.75, 70+midH2))
    backSprie:addChild(drawLb,3)
    self.drawLb=drawLb

    local line2 = CCSprite:createWithSpriteFrameName("acBeerDay_line.png")
    line2:setAnchorPoint(ccp(0.5,0))
    line2:setScaleX(0.75)
    line2:setPosition(ccp(backSprie:getContentSize().width*0.5,100+midH2*2))
    backSprie:addChild(line2)

    local bkgPic,bkgRect
    if appear > 1 then
        bkgPic,bkgRect = "acjjqf_list_bg.png",CCRect(12, 12, 96, 96)
    else
        bkgPic,bkgRect = "panelItemBg.png",CCRect(20, 20, 1, 1)
    end

    local bkgH=160+midH
    local descH=100+midH
    local bkgY = backSprie:getPositionY() - backSprie:getContentSize().height - bkgH * 2 - 20
    -- 35 + (backSprie:getPositionY() - backSprie:getContentSize().height - 35)*0.5 - bkgH - 5  --35 + bkgH * 2 + 10
    local bkg3 =LuaCCScale9Sprite:createWithSpriteFrameName(bkgPic,bkgRect,function()end)
    bkg3:setAnchorPoint(ccp(0.5,0))
    bkg3:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, bkgH))
    bkg3:setPosition(ccp(G_VisibleSizeWidth*0.5,bkgY))
    self.bgLayer:addChild(bkg3)

    local beer1=FormatItem( {beer={{t1=1,index=1}}} )[1]
    local icon_beer1=G_getItemIcon(beer1,100,true,self.layerNum)
    icon_beer1:setAnchorPoint(ccp(0,0.5))
    icon_beer1:setPosition(20,bkgH*0.5)
    bkg3:addChild(icon_beer1)

    local descLb_beer1 = G_LabelTableView(CCSizeMake(bkg3:getContentSize().width-150,descH),getlocal("ac_beerfestival_lab4",{maxNum}),25,kCCTextAlignmentLeft)
    descLb_beer1:setTableViewTouchPriority(-(self.layerNum-1)*20-2)
    descLb_beer1:setMaxDisToBottomOrTop(70)
    descLb_beer1:setPosition(ccp(140, bkgH*0.5-descH*0.5))
    bkg3:addChild(descLb_beer1)

    local bkg4 =LuaCCScale9Sprite:createWithSpriteFrameName(bkgPic,bkgRect,function()end)
    bkg4:setAnchorPoint(ccp(0.5,0))
    bkg4:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, bkgH))
    bkg4:setPosition(ccp(G_VisibleSizeWidth*0.5,bkgY+bkgH+10))
    self.bgLayer:addChild(bkg4)

    local beer2=FormatItem( {beer={{t2=1,index=1}}} )[1]
    local icon_beer2=G_getItemIcon(beer2,100,true,self.layerNum)
    icon_beer2:setAnchorPoint(ccp(0,0.5))
    icon_beer2:setPosition(20,bkgH*0.5)
    bkg4:addChild(icon_beer2)

    local descLb_beer2 = G_LabelTableView(CCSizeMake(bkg3:getContentSize().width-150,descH),getlocal("ac_beerfestival_lab5",{maxNum}),25,kCCTextAlignmentLeft)
    descLb_beer2:setTableViewTouchPriority(-(self.layerNum-1)*20-2)
    descLb_beer2:setMaxDisToBottomOrTop(70)
    descLb_beer2:setPosition(ccp(140, bkgH*0.5-descH*0.5))
    bkg4:addChild(descLb_beer2)

end

function acBeerfestivalTab2:updateUI()
    if self.drawBtn then
        local vo=acBeerfestivalVoApi:getAcVo()
        vo:resetData()
        local maxNum=vo.maxNum
        local payCurNum=vo.payCurNum
        local canDrawNum=vo.canDrawNum

        self.drawLb:setString(getlocal("ac_beerfestival_lab3",{canDrawNum}))
        if canDrawNum>0 then
            self.drawBtn:setEnabled(true)
        else
            self.drawBtn:setEnabled(false)
        end

        local percentStr=payCurNum.."/"..maxNum
        local per=(payCurNum/maxNum)*100
        self.timerSpriteLv:setPercentage(per)
        self.progressLb:setString(percentStr)
        if self.lightSp then
            if per > 0 then
                self.lightSp:setVisible(true)
                local newPosX = self.timerSpriteLv:getPositionX()-499*0.5+499*per*0.01
                if self.lightSp:getPositionX() ~= newPosX then
                    self.lightSp:setPositionX(newPosX)
                end
            else
                self.lightSp:setVisible(false)
            end
        end
    end
end

function acBeerfestivalTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.timerSpriteLv = nil
    self.progressLb = nil
    self.lightSp = nil
    self.drawBtn = nil
    self.drawLb = nil
end
