acJhzzTab2 ={}
function acJhzzTab2:new(layerNum)
        local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=layerNum
    self.tv = nil
    self.loveGems=0
    self.shopTb ={}
    self.buyedTb ={}
    self.isOver=false
    return nc;

end
function acJhzzTab2:dispose( )
    self.bgLayer=nil
    self.layerNum=nil
    self.tv = nil
    self.loveGems=nil
    self.shopTb =nil
    self.buyedTb ={}
end

function acJhzzTab2:init(layerNum)
    local strSize2 = 20
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strSize2 =20
    end
    self.shopTb =acJhzzVoApi:getShopTb( )
    self.buyedTb =acJhzzVoApi:getBuyedTimeTb()
    self.bgLayer=CCLayer:create()
    self.layerNum = layerNum

    local function touch( )
    end 
    -- local wholeBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touch)--拉霸动画背景
    -- wholeBgSp:setContentSize(CCSizeMake(620,G_VisibleSizeHeight-182))
    -- self.bgLayer:addChild(wholeBgSp,1)
    -- wholeBgSp:setAnchorPoint(ccp(0,0))
    -- wholeBgSp:setPosition(ccp(20,23))

    local headBg=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg21.png",CCRect(20,20,1,1),function () do return end end)
    headBg:setContentSize(CCSizeMake(620,140))
    headBg:setAnchorPoint(ccp(0,0))
    headBg:setTouchPriority(-(self.layerNum-1)*20-4)
    headBg:setPosition(ccp(10,G_SH - 298))
    self.bgLayer:addChild(headBg)

    local loveBagIcon = GetBgIcon("acChrisEve_hert.png",nil,"Icon_BG.png",80,100)
    loveBagIcon:setAnchorPoint(ccp(0.5,0.5))
    loveBagIcon:setPosition(ccp(80,80))
    headBg:addChild(loveBagIcon)

    local allloveGems =acJhzzVoApi:getLoveGems()
    local expendLoves = acJhzzVoApi:getExpendLoveGems()
    local loveGems = allloveGems-expendLoves
    self.loveGems =GetTTFLabel(loveGems,25)
    self.loveGems:setAnchorPoint(ccp(0.5,0.5))
    self.loveGems:setPosition(ccp(80,20))
    headBg:addChild(self.loveGems)

    local loveGemsStr = GetTTFLabelWrap(getlocal("activity_jhzz_loveGemsStr"),strSize2,CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    loveGemsStr:setAnchorPoint(ccp(0,0.5))
    loveGemsStr:setPosition(ccp(137,96))
    headBg:addChild(loveGemsStr)

    local aboutLoveGemsStr = GetTTFLabelWrap(getlocal("activity_jhzz_loveGemsDesc"),strSize2,CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    aboutLoveGemsStr:setAnchorPoint(ccp(0,0.5))
    aboutLoveGemsStr:setPosition(ccp(137,66))
    headBg:addChild(aboutLoveGemsStr)

    local tb = {anchorCcp = ccp(1, 0.5),touchNum = 20}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, G_SH-186), 2, "activity_jhzz_d2_tip",tb)

    -- local function touch33(tag,object)
    --     self:openInfo()
    -- end
    -- local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch33,1,nil,0)
    -- menuItemDesc:setAnchorPoint(ccp(1,1))
    -- menuItemDesc:setScale(0.9)
    -- local menuDesc=CCMenu:createWithItem(menuItemDesc)
    -- menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    -- menuDesc:setPosition(ccp(headBg:getContentSize().width-5,headBg:getContentSize().height-5))
    -- headBg:addChild(menuDesc,1)

    self:initTableView()

    return self.bgLayer
end

function acJhzzTab2:eventHandler( handler,fn,idx,cel )
    local strSize2 = 20
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strSize2 =20
    end

   if fn=="numberOfCellsInTableView" then
       return SizeOfTable(self.shopTb)
   elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW,145)-- -100
       
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()

        local function touch( )
        end     
        local WH = 140
        local cellBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(14, 14, 1, 1),touch)
        cellBgSp:setContentSize(CCSizeMake(G_SW,WH))
        self.buyedTb = acJhzzVoApi:getBuyedTimeTb()
        cellBgSp:setAnchorPoint(ccp(0,0))
        cellBgSp:setPosition(ccp(10,0))
        cell:addChild(cellBgSp,3)

        local buyedTimes = 0
        if self.buyedTb  and self.buyedTb["i"..idx+1] then
            buyedTimes =self.buyedTb["i"..idx+1]
        end
        local singleTb = self.shopTb["i"..idx+1]

        local function checkTvScroll()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
        local reward = FormatItem(singleTb["reward"],false)
        local picIcon, iconScale =G_getItemIcon(reward[1],100,true,self.layerNum,checkTvScroll)
        local picName = reward[1].name
        local picNum = reward[1].num
        local picDesc = reward[1].desc
        local buyId = singleTb.id
        local buyTopNum = singleTb.buynum
        local needLoveGems = singleTb.price

        picIcon:setAnchorPoint(ccp(0,0.5))
        picIcon:setTouchPriority(-(self.layerNum-1) * 20 - 2)
        picIcon:setPosition(ccp(15,cellBgSp:getContentSize().height*.5))
        cellBgSp:addChild(picIcon,1)
        local iconNum = picNum
        local iconLabel = GetTTFLabel("x"..iconNum,25)
        iconLabel:setAnchorPoint(ccp(1,0))
        iconLabel:setPosition(ccp(picIcon:getContentSize().width-4,4))
        picIcon:addChild(iconLabel,1)
        iconLabel:setScale(picIcon:getContentSize().width*0.2/25)

        local picNameStr = GetTTFLabelWrap(picName,strSize2,CCSizeMake(250,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        picNameStr:setAnchorPoint(ccp(0,1))
        picNameStr:setPosition(ccp(picIcon:getContentSize().width * iconScale + 30,picIcon:getPositionY()+50))
        cellBgSp:addChild(picNameStr)

        local loveBagIcon = CCSprite:createWithSpriteFrameName("acChrisEve_hert.png")
        loveBagIcon:setAnchorPoint(ccp(1,0.5))
        loveBagIcon:setScale(0.7)
        loveBagIcon:setPosition(ccp(cellBgSp:getContentSize().width-10,cellBgSp:getContentSize().height*0.75))
        cellBgSp:addChild(loveBagIcon)

        local picDescStr = GetTTFLabelWrap(getlocal(picDesc),strSize2,CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        picDescStr:setAnchorPoint(ccp(0,1))
        picDescStr:setPosition(ccp(picIcon:getContentSize().width * iconScale + 30,loveBagIcon:getPositionY()-50))
        cellBgSp:addChild(picDescStr)

        local needLoveGemsStr = GetTTFLabel(needLoveGems,25)
        needLoveGemsStr:setAnchorPoint(ccp(1,0.5))
        needLoveGemsStr:setPosition(ccp(cellBgSp:getContentSize().width-70,cellBgSp:getContentSize().height*0.75))
        cellBgSp:addChild(needLoveGemsStr)

        local function btnclick( ... )
            local allloveGems =acJhzzVoApi:getLoveGems()
            local expendLoves = acJhzzVoApi:getExpendLoveGems()
            local loveGems = allloveGems-expendLoves
            if needLoveGems >loveGems then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_jhzz_noLove"),30)
                do return end
            end
            local function buyCallBack(fn,data)
                  local ret,sData=base:checkServerData(data)
                  if ret ==true then
                    print("buyId---->",buyId)
                    local awardInBuy = acJhzzVoApi:getShopByIdIdx(buyId)
                    G_addPlayerAward(awardInBuy.type,awardInBuy.key,awardInBuy.id,tonumber(awardInBuy.num),nil,true)
                     if sData.data and sData.data.jhzz and sData.data.jhzz.buy then
                        acJhzzVoApi:setBuyedTimeTb(sData.data.jhzz.buy)
                        acJhzzVoApi:setExpendLoveGems(sData.data.jhzz.d)
                      end
                      local allLoves = acJhzzVoApi:getLoveGems()
                      self.loveGems:setString(allLoves - sData.data.jhzz.d)
                      local recordPoint = self.tv:getRecordPoint()
                      self.tv:reloadData()
                      self.tv:recoverToRecordPoint(recordPoint)
                       smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceShop_buySuccess"),30)
                  end

            end
            socketHelper:jhzzSend(buyCallBack,"buy",nil,buyId)

        end 
        local codeGiftbtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",btnclick,1,getlocal("code_gift"),25)
        codeGiftbtn:setAnchorPoint(ccp(1,0.5))
        codeGiftbtn:setScale(0.8)
        local menuDesc=CCMenu:createWithItem(codeGiftbtn)
        menuDesc:setTouchPriority(-(self.layerNum-1)*20-2)
        menuDesc:setPosition(ccp(cellBgSp:getContentSize().width-20,cellBgSp:getContentSize().height*0.25))
        cellBgSp:addChild(menuDesc,1)

        local showCurTimesStr = GetTTFLabel(getlocal("super_weapon_challenge_troops_schedule",{buyedTimes,buyTopNum}),25)
        showCurTimesStr:setAnchorPoint(ccp(1,0.5))
        showCurTimesStr:setPosition(ccp(cellBgSp:getContentSize().width-120,cellBgSp:getContentSize().height*0.75))
        cellBgSp:addChild(showCurTimesStr)

        if buyedTimes>= buyTopNum then
            codeGiftbtn:setEnabled(false)
            showCurTimesStr:setColor(G_ColorRed)
        end

       cell:autorelease()
       return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function acJhzzTab2:openInfo( )
    -- print("in openInfo~~~~~")
    local td=smallDialog:new()
    local tabStr = nil 
    tabStr ={"\n",getlocal("activity_chrisEve_d2_tip2"),"\n",getlocal("activity_chrisEve_d2_tip1"),"\n"}
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,28,{nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil})
    sceneGame:addChild(dialog,self.layerNum+1)
end
function acJhzzTab2:refresh( )
    local allloveGems =acJhzzVoApi:getLoveGems()
    local expendLoves = acJhzzVoApi:getExpendLoveGems()
    local loveGems = allloveGems-expendLoves
    self.loveGems:setString(loveGems)
end

function acJhzzTab2:initTableView()
    local function callBack(...)
           return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_VisibleSizeHeight-305),nil)
    self.bgLayer:addChild(self.tv,1)
    self.tv:setPosition(ccp(0,0))
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1) * 20 - 3)
    self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
    self.tv:setMaxDisToBottomOrTop(120)
end