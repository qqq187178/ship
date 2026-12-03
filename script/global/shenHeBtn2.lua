shenHeBtn2 = {}

function shenHeBtn2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.lab1=nil
    self.lab2=nil
    self.btn=nil
    self.goldSp=nil
    self.goldLb=nil
    self.cost=0
    self.str1=""
    return nc
end

function shenHeBtn2:init(btnType,str1,cost,handler)
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/shenHeImg.plist")

    self.str1=str1 or ""
    self.cost=cost or 0

    local btnName
    local btnName_down
    if btnType==1 then
        btnName="BtnOkSmall"
        btnName_down="BtnOkSmall_Down"
    elseif btnType==2 then
        btnName="ac_common_btn1"
        btnName_down="ac_common_btn2"
    elseif btnType==3 then
        btnName="ac_common_btn3"
        btnName_down="ac_common_btn4"
    end

    local selectN = CCSprite:createWithSpriteFrameName(btnName..".png");
    local selectS = CCSprite:createWithSpriteFrameName(btnName_down..".png");
    local selectD = GraySprite:createWithSpriteFrameName(btnName_down..".png");
    self.btn = CCMenuItemSprite:create(selectN,selectS,selectD);

    local btnW=self.btn:getContentSize().width
    local btnH=self.btn:getContentSize().height

    self.lab1=GetTTFLabelWrap(getlocal("daily_lotto_tip_2"),25,CCSizeMake(btnW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter);
    self.lab1:setPosition(ccp(btnW*0.5,btnH*0.5))
    self.btn:addChild(self.lab1,6)

    self.lab2=GetTTFLabelWrap("",25,CCSizeMake(btnW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter);
    self.lab2:setPosition(ccp(btnW*0.5,btnH*0.5))
    self.btn:addChild(self.lab2,6)

    self.goldSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    self.btn:addChild(self.goldSp)
    self.goldSp:setScale(1.2)

    self.goldLb=GetTTFLabel(cost,25)
    self.btn:addChild(self.goldLb)

    self.btn:registerScriptTapHandler(handler)
    self:updata(false,cost)
end

function shenHeBtn2:updata(isFree,cost)
    if isFree==true then
        self.lab1:setVisible(true)
        self.lab2:setVisible(false)
        self.goldSp:setVisible(false)
        self.goldLb:setVisible(false)
    else
        self.lab1:setVisible(false)
        self.lab2:setVisible(true)
        self.goldSp:setVisible(true)
        self.goldLb:setVisible(true)
    end

    local btnW=self.btn:getContentSize().width
    local btnH=self.btn:getContentSize().height
    self.lab2:setString(self.str1)
    local tw=self.goldSp:getContentSize().width+self.goldLb:getContentSize().width+10
    self.goldSp:setPosition(ccp(btnW*0.5-tw*0.5+self.goldSp:getContentSize().width*0.5, btnH+15))
    self.goldLb:setPosition(ccp(self.goldSp:getPositionX()+self.goldSp:getContentSize().width+5,self.goldSp:getPositionY()))
    
    if cost then
        self.goldLb:setString(cost)
        if cost==0 then
            self.goldLb:setVisible(false)
            self.goldSp:setVisible(false)
        else
            self.goldLb:setVisible(true)
            self.goldSp:setVisible(true)
        end
    end

    if playerVoApi:getGems()>=self.cost then
        self.goldLb:setColor(G_ColorYellowPro)
    else
        self.goldLb:setColor(G_ColorRed)
    end
end

function shenHeBtn2:setEnabled(bool)
    self.btn:setEnabled(bool)
end