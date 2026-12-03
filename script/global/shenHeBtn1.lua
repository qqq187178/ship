shenHeBtn1 = {}

function shenHeBtn1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.lab1=nil
    self.lab2=nil
    self.lab3=nil
    self.btn=nil
    self.goldSp=nil
    self.goldLb=nil
    self.cost=0
    self.str1=""
    self.str2=""
    return nc
end

function shenHeBtn1:init(btnType,str1,str2,cost,handler)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/shenHe.plist")

    self.str1=str1 or ""
    self.str2=str2 or ""
    self.cost=cost or 0

    local btnName
    local btnName_down
    local fsize=20
    if btnType==1 then
        btnName="sh_btn1"
        btnName_down="sh_btn1_down"
        fsize=20
    elseif btnType==2 then
        btnName="sh_btn2"
        btnName_down="sh_btn2_down"
        fsize=18
    elseif btnType==3 then
        btnName="acSlotMachine_btn"
        btnName_down="acSlotMachine_btn"
        fsize=18
    end

    local selectN = CCSprite:createWithSpriteFrameName(btnName..".png");
    local selectS = CCSprite:createWithSpriteFrameName(btnName_down..".png");
    local selectD = GraySprite:createWithSpriteFrameName(btnName_down..".png");
    self.btn = CCMenuItemSprite:create(selectN,selectS,selectD);

    local btnW=self.btn:getContentSize().width
    local btnH=self.btn:getContentSize().height

    local str=getlocal("daily_lotto_tip_2")
    if self.str2=="" or self.str2==nil then
        str=self.str1
    end
    self.lab1=GetTTFLabelWrap(str,25,CCSizeMake(btnW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter);
    self.lab1:setPosition(ccp(btnW*0.5,btnH*0.5))
    self.btn:addChild(self.lab1,6)

    self.lab2=GetTTFLabelWrap("",fsize,CCSizeMake(btnW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter);
    self.lab2:setPosition(ccp(btnW*0.5,btnH*0.7))
    self.btn:addChild(self.lab2,6)

    self.lab3=GetTTFLabelWrap("",20,CCSizeMake(btnW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter);
    self.lab3:setPosition(ccp(btnW*0.5,btnH*0.3))
    self.btn:addChild(self.lab3,6)
    self.lab3:setColor(ccc3(255,239,55))

    self.goldSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    self.btn:addChild(self.goldSp)
    self.goldSp:setScale(1.2)

    self.goldLb=GetTTFLabel(cost,25)
    self.btn:addChild(self.goldLb)

    self.costLb=GetTTFLabel(getlocal("daily_lotto_tip_2"),22)
    self.btn:addChild(self.costLb)
    self.costLb:setPosition(ccp(btnW*0.5,btnH+15))
    self.costLb:setVisible(false)

    self.btn:registerScriptTapHandler(handler)
    self:updata(false,cost)
end

function shenHeBtn1:updataLab(str1,str2)
    self.str1=str1 or ""
    self.str2=str2 or ""

    local str=getlocal("daily_lotto_tip_2")
    if self.str2=="" or self.str2==nil then
        str=self.str1
    end
    self.lab1:setString(str)
    self.lab2:setString(self.str1)
    self.lab3:setString(self.str2)
end

--钻石隐藏，显示免费文字，按钮文字不变
function shenHeBtn1:setCostFree(isFree)
   if isFree==true then
        self.goldSp:setVisible(false)
        self.goldLb:setVisible(false)
        self.costLb:setVisible(true)
    else
        self.goldSp:setVisible(true)
        self.goldLb:setVisible(true)
        self.costLb:setVisible(false)
    end
end

function shenHeBtn1:updata(isFree,cost)
    if self.str2=="" or self.str2==nil then
        isFree=true
    end
    if isFree==true then
        self.lab1:setVisible(true)
        self.lab2:setVisible(false)
        self.lab3:setVisible(false)
        self.goldSp:setVisible(false)
        self.goldLb:setVisible(false)
    else
        self.lab1:setVisible(false)
        self.lab2:setVisible(true)
        self.lab3:setVisible(true)
        self.goldSp:setVisible(true)
        self.goldLb:setVisible(true)
    end

    local btnW=self.btn:getContentSize().width
    local btnH=self.btn:getContentSize().height
    self.lab2:setString(self.str1)
    self.lab3:setString(self.str2)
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

function shenHeBtn1:setEnabled(bool)
    self.btn:setEnabled(bool)
end