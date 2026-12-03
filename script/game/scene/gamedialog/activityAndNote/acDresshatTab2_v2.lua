acDresshatTab2_v2=commonDialog:new()

function acDresshatTab2_v2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acDresshatTab2_v2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    self:updateUI()
    return self.bgLayer
end

function acDresshatTab2_v2:initTableView()
    local midH=0
    local midH2=0
    if G_isIphone5()==true or G_isIphoneX() == true then
        midH=30
        midH2=20
    end
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acBeerDay_bkg2.png",CCRect(50, 25, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, 415+midH*3.5-20))
    backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-170-yPosOffset/4))
    self.bgLayer:addChild(backSprie,2)
    -- backSprie:setOpacity(0)

    local vo=acDresshatVoApi:getAcVo()
    local maxNum=vo.rechargeNum or 0
    local payCurNum=vo.gem or 0
    local canDrawNum=vo.gn or 0
    local bkgW=backSprie:getContentSize().width
    local bkgH=backSprie:getContentSize().height

    -- local groupSelf = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
    -- groupSelf:setPosition(ccp(bkgW*0.5, bkgH-10))
    -- groupSelf:setAnchorPoint(ccp(0.5,1))
    -- backSprie:addChild(groupSelf)

    -- local titlelb = GetTTFLabel(getlocal("activity_cjdcj_lab1"),30)
    -- titlelb:setAnchorPoint(ccp(0.5,1))
    -- titlelb:setColor(G_ColorYellowPro)
    -- titlelb:setPosition(ccp(bkgW*0.5, bkgH-20))
    -- backSprie:addChild(titlelb,3)

    -- local line1 = CCSprite:createWithSpriteFrameName("acBeerDay_line.png")
    -- line1:setAnchorPoint(ccp(0.5,0))
    -- line1:setScaleX(0.3)
    -- line1:setPosition(ccp(backSprie:getContentSize().width*0.5,bkgH-65))
    -- backSprie:addChild(line1)

    local descLb = G_LabelTableView(CCSizeMake(bkgW-20,60),getlocal("activity_cjdcj_lab2",{maxNum}),G_t5,kCCTextAlignmentCenter)
    descLb:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    descLb:setMaxDisToBottomOrTop(70)
    descLb:setPosition(ccp(10, bkgH-20-100+50))
    backSprie:addChild(descLb,3)

    local percentStr=payCurNum.."/"..maxNum
    local per=(payCurNum/maxNum)*100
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


    local payRd=FormatItem(vo.recharge,true,true)
    local len=SizeOfTable(payRd)
    for k,v in pairs(payRd) do
        local icon,iconScale=G_getItemIcon(v,100,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,1))
        icon:setPosition(bkgW*0.5+(k-1)*105-(len-1)*105*0.5,descLb:getPositionY()-70-midH2*2-yPosOffset/6)
        backSprie:addChild(icon)
        local numLb=GetTTFLabel("x"..v.num,25)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(icon:getContentSize().width-5,5)
        numLb:setScale(1/iconScale)
        icon:addChild(numLb)
    end

    local function touch(tag,object)
        G_closeAllCommonDialog()
        vipVoApi:showRechargeDialog(self.layerNum+1)
    end
    local payBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",touch,nil,getlocal("recharge"),25,0)
    payBtn:setAnchorPoint(ccp(0.5,0))
    payBtn:setScale(0.8)
    local payMenu=CCMenu:createWithItem(payBtn)
    payMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    payMenu:setPosition(ccp(bkgW*0.25, 10+midH2+50-20))
    backSprie:addChild(payMenu)

    local function touch2(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            print_r(sData,"dresshat_charge")
            if ret==true then
                local acVo=acDresshatVoApi:getAcVo()
                acDresshatVoApi:daDian(4,acVo.gn)
                acDresshatVoApi:updata(sData.data.dresshat)
                
                local award = {}
                for k,v in pairs(sData.data.dresshat.reward) do
                    local obj=FormatItem(v)[1]
                    table.insert(award,obj)
                    G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                end
                G_showRewardTip(award,true)
                self:updateUI()
            end
        end
        socketHelper:dresshat_charge(realSwitchSubTab)
    end
    local drawBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",touch2,2,getlocal("superEquipLimit_tab1_drawBtn"),25,101)
    drawBtn:setAnchorPoint(ccp(0.5,0))
    drawBtn:setScale(0.8)
    local drawMenu=CCMenu:createWithItem(drawBtn)
    drawMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    drawMenu:setPosition(ccp(bkgW*0.75, 10+midH2+50-20))
    backSprie:addChild(drawMenu)
    self.drawBtn=drawBtn

    local drawLb = GetTTFLabel(canDrawNum,25)
    drawLb:setAnchorPoint(ccp(0.5,0))
    drawLb:setPosition(ccp(bkgW*0.75, 70+midH2+50-20))
    backSprie:addChild(drawLb,3)
    self.drawLb=drawLb

    local bkg3 =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 1, 1),function()end)
    bkg3:setAnchorPoint(ccp(0.5,0.5))
    bkg3:setContentSize(CCSizeMake(600, 150))
    bkg3:setPosition(ccp(G_VisibleSizeWidth*0.5,300+yPosOffset/8))
    self.bgLayer:addChild(bkg3)
    
    local boxSign1=CCSprite:createWithSpriteFrameName("acDresshat_color3.png")
    boxSign1:setAnchorPoint(ccp(0,0.5))
    boxSign1:setPosition(ccp(40+20,bkg3:getPositionY()+10-5))
    self.bgLayer:addChild(boxSign1,2)
    local boxSign2=CCSprite:createWithSpriteFrameName("acDresshat_color1.png")
    boxSign2:setAnchorPoint(ccp(0,0.5))
    boxSign2:setPosition(ccp(58+20,bkg3:getPositionY()-10-5))
    self.bgLayer:addChild(boxSign2,2)

    local descLb1=GetTTFLabelWrap(getlocal("activity_cjdcj_lab4",{maxNum}),G_t10,CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb1:setAnchorPoint(ccp(0,0.5))
    descLb1:setPosition(ccp(180,bkg3:getPositionY()))
    self.bgLayer:addChild(descLb1)
    descLb1:setFontSize(22)

    local bkg4 =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 1, 1),function()end)
    bkg4:setAnchorPoint(ccp(0.5,0.5))
    bkg4:setContentSize(CCSizeMake(600, 150))
    bkg4:setPosition(ccp(G_VisibleSizeWidth*0.5,120+yPosOffset/8))
    self.bgLayer:addChild(bkg4)

    local boxSign3=CCSprite:createWithSpriteFrameName("acDresshat_color3.png")
    boxSign3:setAnchorPoint(ccp(0,0.5))
    boxSign3:setPosition(ccp(40+20,bkg4:getPositionY()+10-5))
    self.bgLayer:addChild(boxSign3,2)
    local boxSign4=CCSprite:createWithSpriteFrameName("acDresshat_color2.png")
    boxSign4:setAnchorPoint(ccp(0,0.5))
    boxSign4:setPosition(ccp(58+20,bkg4:getPositionY()-10-5))
    self.bgLayer:addChild(boxSign4,2)

    local descLb2=GetTTFLabelWrap(getlocal("activity_cjdcj_lab5",{maxNum}),G_t10,CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb2:setAnchorPoint(ccp(0,0.5))
    descLb2:setPosition(ccp(180,bkg4:getPositionY()))
    self.bgLayer:addChild(descLb2)
    descLb2:setFontSize(22)
end

function acDresshatTab2_v2:updateUI()
    if self.drawBtn then
        local vo=acDresshatVoApi:getAcVo()
        vo:resetData()
        local maxNum=vo.rechargeNum or 0
        local payCurNum=vo.gem or 0
        local canDrawNum=vo.gn or 0

        self.drawLb:setString(getlocal("activity_cjdcj_lab3",{canDrawNum}))
        if canDrawNum>0 then
            self.drawBtn:setEnabled(true)
        else
            self.drawBtn:setEnabled(false)
        end

        local percentStr=payCurNum.."/"..maxNum
        local per=(payCurNum/maxNum)*100
        self.timerSpriteLv:setPercentage(per)
        self.progressLb:setString(percentStr)
    end
end

function acDresshatTab2_v2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
