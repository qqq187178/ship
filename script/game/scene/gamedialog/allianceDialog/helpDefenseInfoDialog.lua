helpDefenseInfoDialog=commonDialog:new()

function helpDefenseInfoDialog:new(helpDefendVo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.confirmBtn=nil
    nc.helpDefendVo = helpDefendVo
    
    G_ap("public/acNewUI")
    return nc
end

function helpDefenseInfoDialog:initTableView()    

    self.panelLineBg:setVisible(false)

    G_addSp(self.bgLayer, ccp(0,0), "ac_newBkg.jpg", {anchorCcp=ccp(0,0), childNum=1})

    local backSprie=CCSprite:createWithSpriteFrameName("newUI_titleBkg1.png")
    backSprie:setAnchorPoint(ccp(0.5,0.5))
    backSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-275));
    self.bgLayer:addChild(backSprie,1)

    local titleLable2 = GetTTFLabel(getlocal("fleetInfoTitle2"),G_t4)
    titleLable2:setAnchorPoint(ccp(0.5,0.5))
    titleLable2:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height/2));
    titleLable2:setColor(G_ColorWhite)
    backSprie:addChild(titleLable2,2)
    
    local strState=getlocal("state4")
    local addX=40;
    local stateLable = GetTTFLabel(strState,G_t4)
    stateLable:setAnchorPoint(ccp(0,0.5))
    stateLable:setPosition(90-addX,self.bgLayer:getContentSize().height-G_is5x(120,100))
    stateLable:setColor(G_ColorWhite)
    self.bgLayer:addChild(stateLable,1)
    
    local lefttime=0
    if self.helpDefendVo.status==0 then
        lefttime=self.helpDefendVo.time-base.serverTime
    end
    if lefttime<0 then
        lefttime=0
    end
    local time= GetTimeStr(lefttime)
    
    local timeLable = GetTTFLabel(getlocal("costTime1",{time}),G_t4)
    timeLable:setAnchorPoint(ccp(0,0.5))
    timeLable:setPosition(90-addX,self.bgLayer:getContentSize().height-G_is5x(170,150))
    timeLable:setColor(G_ColorWhite)
    self.bgLayer:addChild(timeLable,1)
    
    
    
    local temTb={};
    for k,v in pairs(self.helpDefendVo.tankInfoTab) do
        if v[1]~=nil then
            local slotId=tonumber(RemoveFirstChar(v[1]))
            temTb[k]={slotId,v[2]}
        end
    end
        
    local fleetload=FormatNumber(tankVoApi:getAttackTanksCarryResource(temTb))
    local fleetLb=GetTTFLabel(getlocal("limitLoad",{fleetload}),G_t4);
    fleetLb:setAnchorPoint(ccp(0,0.5));
    fleetLb:setPosition(90-addX,self.bgLayer:getContentSize().height-G_is5x(220,200))
    fleetLb:setColor(G_ColorWhite)
    self.bgLayer:addChild(fleetLb,2);

    -- local status=self.helpDefendVo.status
    local function confirmCallback()
        PlayEffect(audioCfg.mouseClick)
        local function confirmHandler(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local helpDefend=helpDefendVoApi:getHelpDefend(self.helpDefendVo.id)
                if helpDefend.status==1 then
                    helpDefendVoApi:updateStatus(self.helpDefendVo.id,2)
                    if self.confirmBtn then
                        tolua.cast(self.confirmBtn:getChildByTag(101),"CCLabelTTF"):setString(getlocal("cancel"))
                    end
                elseif helpDefend.status==2 then
                    helpDefendVoApi:updateStatus(self.helpDefendVo.id,1)
                    if self.confirmBtn then
                        tolua.cast(self.confirmBtn:getChildByTag(101),"CCLabelTTF"):setString(getlocal("accpet"))
                    end
                end
            end
        end
        socketHelper:troopSethelpdefense(self.helpDefendVo.id,self.helpDefendVo.uid,confirmHandler)
    end
    if self.helpDefendVo.status==2 then
        self.confirmBtn=GetButtonItem6("newUI_btn4.png",confirmCallback,getlocal("cancel"),G_t5,101)
    else
        self.confirmBtn=GetButtonItem6("newUI_btn4.png",confirmCallback,getlocal("accpet"),G_t5,101)
    end
    local scale=1
    self.confirmBtn:setScale(scale)
    local confirmMenu=CCMenu:createWithItem(self.confirmBtn)
    confirmMenu:setPosition(ccp(200,50))
    confirmMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:addChild(confirmMenu,1)
    if lefttime>0 then
        self.confirmBtn:setEnabled(false)
    end

    local function returnCallback()
        PlayEffect(audioCfg.mouseClick)
        local function returnHandler(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                helpDefendVoApi:deleteOne(self.helpDefendVo.id)
                self:close()
            end
        end
        local cid=RemoveFirstChar(self.helpDefendVo.id)
        socketHelper:helpTroopBack(cid,self.helpDefendVo.uid,returnHandler)
    end
    local returnItem=GetButtonItem6("newUI_btn5.png",returnCallback,getlocal("coverFleetBack"),G_t5)
    returnItem:setScale(scale)
    local returnMenu=CCMenu:createWithItem(returnItem)
    returnMenu:setPosition(ccp(450,50))
    returnMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:addChild(returnMenu,1)
    if lefttime>0 then
        returnItem:setEnabled(false)
    end

    local sizeLb=220*2+150
    local temHight=0
    if G_isIphoneX() == true then
        temHight=150
    elseif G_isIphone5() == true then
        temHight=120
    end
    for k=1,6 do

        local width = self.bgLayer:getContentSize().width-(math.ceil(k/3))*260
        local height = sizeLb-(((k-1)%3)*210+60)
        
        local function touchClick(hd,fn,idx)
        
        end
        local bgSp =LuaCCScale9Sprite:createWithSpriteFrameName("BgEmptyTank.png",CCRect(10, 10, 20, 20),touchClick)
        bgSp:setContentSize(CCSizeMake(150, 150))
        bgSp:ignoreAnchorPointForPosition(false)
        bgSp:setAnchorPoint(ccp(0,0))
        bgSp:setIsSallow(false)
        bgSp:setTouchPriority(-(self.layerNum-1)*20-2)
        bgSp:setPosition(ccp(width,height+temHight))
        self.bgLayer:addChild(bgSp,1)
        
        local v=nil
        if self.helpDefendVo.tankInfoTab~=nil then
            v=self.helpDefendVo.tankInfoTab[k]
        end
        if v[1]~=nil and v[2]~=nil and v[2]>0 then
            local slotId=tonumber(RemoveFirstChar(v[1]))
            local icon = CCSprite:createWithSpriteFrameName(tankCfg[slotId].icon)
            icon:setPosition(getCenterPoint(bgSp))
            bgSp:addChild(icon,2)
            
            local str=(getlocal(tankCfg[slotId].name)).."("..tostring(v[2])..")"
            local descLable = GetTTFLabelWrap(str,22,CCSizeMake(260, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            descLable:setAnchorPoint(ccp(0.5,1))
            descLable:setPosition(ccp(width+bgSp:getContentSize().width/2,height-20+temHight+10))
            self.bgLayer:addChild(descLable,2)
        end
        
    end

end

function helpDefenseInfoDialog:dispose()
    G_rp("public/acNewUI")
end
