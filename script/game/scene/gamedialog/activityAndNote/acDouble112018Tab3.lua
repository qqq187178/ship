acDouble112018Tab3 ={}
function acDouble112018Tab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.sendTime=10
    return nc;

end
function acDouble112018Tab3:init(layerNum,gotoTab1Fun)
    self.bgLayer=CCLayer:create()
    self.layerNum = layerNum
    self.gotoTab1Fun=gotoTab1Fun

    self:initView()
    return self.bgLayer
end

function acDouble112018Tab3:initView()
    local fsize = 35
    local fontSize = 25
    local kqsize=30
    if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
        fsize=25
        fontSize = 18
        kqsize=25
    end
    local timePosW =260
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        timePosW = 190
    end

    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),fontSize)
    acLabel:setAnchorPoint(ccp(0,1))
    acLabel:setPosition(ccp(70,self.bgLayer:getContentSize().height-180))
    acLabel:setColor(G_ColorYellow)
    self.bgLayer:addChild(acLabel,2)

    local acVo = acDouble112018VoApi:getAcVo()
    local timeStr=acDouble112018VoApi:getEndStr()
    local messageLabel=GetTTFLabel(timeStr,fontSize)
    messageLabel:setAnchorPoint(ccp(0,1))
    messageLabel:setPosition(ccp(acLabel:getPositionX()+acLabel:getContentSize().width, acLabel:getPositionY()))
    self.bgLayer:addChild(messageLabel)

    local function touch33(...)
        local td=smallDialog:new()
      -- local openTimeTb=acDouble112018VoApi:getStEdTime( )
      -- local tabTitle_1 = "activity_Double112018_tab1_v"..self.version
      -- local tabTitle_2 = "activity_Double112018_tab2_v"..self.version
      local tabStr = nil 
      tabStr ={"\n",getlocal("ac_sgshop_tab3_info4"),"\n",getlocal("ac_sgshop_tab3_info3"),"\n",getlocal("ac_sgshop_tab3_info2"),"\n",getlocal("ac_sgshop_tab3_info1"),"\n"}
      local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil)
      sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch33,1,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,1))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-35,acLabel:getPositionY()+20))
    self.bgLayer:addChild(menuDesc,55)

    self.tvW=G_VisibleSizeWidth-80
    self.tvH=900
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvW,G_VisibleSizeHeight-220-35),nil)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(40,35))
    self.bgLayer:addChild(self.tv)
end

function acDouble112018Tab3:eventHandler( handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvW, self.tvH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        
        local sy=self:initTop(cell)
        self:initBottom(cell,sy)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acDouble112018Tab3:initTop(cell)
    local sy=0
    local vo=acDouble112018VoApi:getAcVo()
    local groupSelf = CCSprite:createWithSpriteFrameName("ac_double112018_bkg3.png")
    groupSelf:setPosition(ccp(self.tvW*0.5,self.tvH-10))
    groupSelf:setAnchorPoint(ccp(0.5,1))
    cell:addChild(groupSelf)

    local groupStr = GetTTFLabel(getlocal("ac_sgshop_lab7"),25)
    groupStr:setAnchorPoint(ccp(0.5,0.5))
    groupStr:setPosition(ccp(groupSelf:getPositionX(),groupSelf:getPositionY()-25))
    cell:addChild(groupStr)

    local bspH=160
    sy=groupSelf:getPositionY()-groupSelf:getContentSize().height-10
    for k,v in pairs(vo.rechargeTb) do
        sy=sy-bspH

        local bsp=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
        bsp:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,bspH-5))
        bsp:setAnchorPoint(ccp(0,0))
        bsp:setPosition(ccp(0,sy))
        bsp:setTouchPriority(-(self.layerNum-1)*20-1)
        cell:addChild(bsp,1)

        local sp=CCSprite:createWithSpriteFrameName("acSgshop_icon1.png")
        sp:setAnchorPoint(ccp(0,0.5))
        sp:setPosition(20,bspH*0.5)
        bsp:addChild(sp)

        local proNum=vo.charge-vo.rechargeTb[k]*vo["cbg"..k]
        local acLabel = GetTTFLabel(proNum.."/"..vo.rechargeTb[k],22)
        acLabel:setAnchorPoint(ccp(0,1))
        acLabel:setPosition(ccp(130,bspH-30))
        bsp:addChild(acLabel)

        local fsize=20
        if G_isLongLanguage() then
            fsize=16
        end
        local descLb=GetTTFLabelWrap(getlocal("ac_sgshop_lab5",{vo.rechargeTb[k],vo.rechargeBackTb[k],vo.rechargeGetTb[k]}),fsize,CCSizeMake(self.tvW-300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0,1))
        descLb:setPosition(ccp(130, acLabel:getPositionY()-30))
        bsp:addChild(descLb)

        local function drawHandler(tag,object)
          local function drawBigFun(fn,data)
            local ret,sData = base:checkServerData(data)
              if ret==true and sData.data.double112018 then
                    acDouble112018VoApi:getAcVo():updateSpecialData(sData.data.double112018)
                    if sData.data.double112018.buyshop then
                         acDouble112018VoApi:setbuyShopNums(sData.data.double112018.buyshop)
                    end
                    self:updateUI()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("receivereward_received_success"),30)

                    local goldNum=vo.rechargeTb[tag]
                    local infoTb=sData.data.reward
                    require "luascript/script/game/scene/gamedialog/activityAndNote/acDouble112018DrawDialog"
                    local sd=acDouble112018DrawDialog:new(self.layerNum+1)
                    local dialog=sd:init(goldNum,infoTb)
                    sceneGame:addChild(dialog,self.layerNum+1)
                end
          end
          socketHelper:double112018PanicBuying(drawBigFun,"personalbag",nil,nil,nil,nil,nil,tag)
        end

        local function goRecharge()
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end

        local drawNum=math.floor(vo.charge/vo.rechargeTb[k]-vo["cbg"..k])
        local drawNumLb = GetTTFLabel(getlocal("ac_sgshop_lab11",{drawNum}),22)
        drawNumLb:setAnchorPoint(ccp(0.5,0))
        drawNumLb:setPosition(ccp(self.tvW-80,100))
        bsp:addChild(drawNumLb)

        local buyItem
        if drawNum>0 then
            drawNumLb:setVisible(true)
            buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",drawHandler,k,getlocal("superEquipLimit_tab1_drawBtn"),25)
        else
            drawNumLb:setVisible(false)
            buyItem = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",goRecharge,nil,getlocal("ac_anniversary2_btn_gocharge"),25)
        end

        buyItem:setScale(0.8)
        buyItem:setAnchorPoint(ccp(1,0))
        local buyBtn = CCMenu:createWithItem(buyItem)
        buyBtn:setPosition(ccp(self.tvW-20,20))
        buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        bsp:addChild(buyBtn)
    end

    return sy
end

function acDouble112018Tab3:initBottom(cell,sy)
    local vo=acDouble112018VoApi:getAcVo()
    local groupSelf = CCSprite:createWithSpriteFrameName("ac_double112018_bkg3.png")
    groupSelf:setPosition(ccp(self.tvW*0.5,sy-50))
    groupSelf:setAnchorPoint(ccp(0.5,1))
    cell:addChild(groupSelf)

    local groupStr = GetTTFLabel(getlocal("ac_sgshop_lab8"),25)
    groupStr:setAnchorPoint(ccp(0.5,0.5))
    groupStr:setPosition(ccp(groupSelf:getPositionX(),groupSelf:getPositionY()-25))
    cell:addChild(groupStr)

    local bspH=160
    sy=groupSelf:getPositionY()-groupSelf:getContentSize().height-10
    for k,v in pairs(vo.consumeTb) do
        sy=sy-bspH

        local bsp=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
        bsp:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,bspH-5))
        bsp:setAnchorPoint(ccp(0,0))
        bsp:setPosition(ccp(0,sy))
        bsp:setTouchPriority(-(self.layerNum-1)*20-1)
        cell:addChild(bsp,1)

        local sp=CCSprite:createWithSpriteFrameName("acSgshop_icon2.png")
        sp:setAnchorPoint(ccp(0,0.5))
        sp:setPosition(20,bspH*0.5)
        bsp:addChild(sp)

        local proNum=vo.ugm-vo.consumeTb[k]*vo["ubg"..k]
        local acLabel = GetTTFLabel(proNum.."/"..vo.consumeTb[k],22)
        acLabel:setAnchorPoint(ccp(0,1))
        acLabel:setPosition(ccp(130,bspH-30))
        bsp:addChild(acLabel)

        local fsize=20
        if G_isLongLanguage() then
            fsize=16
        end
        local descLb=GetTTFLabelWrap(getlocal("ac_sgshop_lab6",{vo.consumeTb[k],vo.consumeBackTb[k],vo.consumeGetTb[k]}),fsize,CCSizeMake(self.tvW-300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0,1))
        descLb:setPosition(ccp(130, acLabel:getPositionY()-30))
        bsp:addChild(descLb)

        local function shareHandler(tag,object)
            local function drawBigFun(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true and sData.data.double112018 then
                    self.sendTime=0
                    acDouble112018VoApi:getAcVo():updateSpecialData(sData.data.double112018)
                    self:updateUI()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),30)

                    local vo=acDouble112018VoApi:getAcVo()
                    local info=sData.data.redbaginfo
                    local cost=vo.consumeTb[ info[6] ]
                    local sendStr=getlocal("ac_sgshop_lab17",{cost})
                    local params=playerVoApi:getPlayerDataForChatMsg(3,2,sendStr)
                    params.double112018=info[2]
                    params.double112018Ts=vo.et
                    params.sendStr=sendStr
                    params.playerId=info[2]
                    params.id=info[1]
                    params.goldNum=cost
                    local aid=playerVoApi:getPlayerAid()
                    if aid~=0 then
                        chatVoApi:sendChatMessage(aid+1,playerVoApi:getUid(),G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),0,sendStr,params)
                    end
                end
          end
            local function buyGems()
                socketHelper:double112018PanicBuying(drawBigFun,"sendbag",nil,nil,nil,nil,nil,tag)
            end

            --5秒限制
            if self.sendTime<5 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_sgshape_five_error"),30)
                do return end
            end

            local aid=playerVoApi:getPlayerAid()
            if aid==0 then
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("ac_sgshop_lab14"),nil,self.layerNum+1)
            else
                buyGems()
            end
        end

        local function goToPay()
            if self.gotoTab1Fun then
                self.gotoTab1Fun()
            end
        end

        local drawNum=math.floor(vo.ugm/vo.consumeTb[k]-vo["ubg"..k])
        local drawNumLb = GetTTFLabel(getlocal("ac_sgshop_lab11",{drawNum}),22)
        drawNumLb:setAnchorPoint(ccp(0.5,0))
        drawNumLb:setPosition(ccp(self.tvW-80,100))
        bsp:addChild(drawNumLb)

        local buyItem
        if drawNum>0 then
            drawNumLb:setVisible(true)
            buyItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",shareHandler,k,getlocal("ac_beerfestival_lab11"),25)
        else
            drawNumLb:setVisible(false)
            buyItem = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",goToPay,nil,getlocal("ac_sgshop_lab12"),25)
        end

        buyItem:setScale(0.8)
        buyItem:setAnchorPoint(ccp(1,0))
        local buyBtn = CCMenu:createWithItem(buyItem)
        buyBtn:setPosition(ccp(self.tvW-20,20))
        buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        bsp:addChild(buyBtn)
    end
end

function acDouble112018Tab3:tick()
    self.sendTime=self.sendTime+1
end

function acDouble112018Tab3:updateUI()
    if self.tv then
        self.tv:reloadData()
    end
end

function acDouble112018Tab3:dispose( )
    
    self.bgLayer=nil
    self.layerNum=nil
    
end
