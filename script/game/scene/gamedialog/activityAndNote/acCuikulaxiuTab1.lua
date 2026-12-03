acCuikulaxiuTab1={

}

function acCuikulaxiuTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil
    self.bgLayer=nil
   
    self.layerNum=nil

    self.gotoMenu = nil

    return nc;

end

function acCuikulaxiuTab1:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    
    self:initTableView()


    return self.bgLayer
end

-- 更新领奖按钮显示
function acCuikulaxiuTab1:update()
    if self.tv then
        self.tv:reloadData()
    end
    if self.medalsLb then
        self.medalsLb:setString(acCuikulaxiuVoApi:getMyPoint())
    end
end

function acCuikulaxiuTab1:initTableView()
    local vo = acCuikulaxiuVoApi:getAcVo()

    local bannerBkg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), "ac_cklx_banner.png", {anchorCcp=ccp(0.5,1),childNum=0})
    local bw = G_getW(bannerBkg)
    local bh = G_getH(bannerBkg)

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt, ccp(G_SW*0.5, G_SH - 160), {anchorCcp=ccp(0.5,1), type=1, fsize=22})

    local paramTb = {{},{acCuikulaxiuVoApi:getRankMinPoint()}}
    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 3, "activity_cuikulaxiu_rankTip",{touchNum=5, scale=1, paramTb=paramTb})

    self.descTv,self.descLb=G_LabelTableView(CCSize(330,120),getlocal("activity_cuikulaxiu_content"),22,kCCTextAlignmentCenter)
    self.descTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.descTv:setAnchorPoint(ccp(0,0))
    self.descTv:setPosition(ccp(280,35))
    bannerBkg:addChild(self.descTv,2)
    self.descTv:setMaxDisToBottomOrTop(50)

    local titleBkg = G_addScale9Sp(self.bgLayer, ccp(10, G_getPy(bannerBkg)-bh-5), "acTopBkg.png", CCRect(0, 0, 0, 0), CCSizeMake(G_SW-20, 36), {anchorCcp=ccp(0,1), childNum=1})
    self.tx1 = 95
    self.tx2 = 405
    G_addLb(titleBkg, ccp(self.tx1-10, G_getH(titleBkg)*0.5), getlocal("ac_cklx_subTitle1"), 20, {anchorCcp=ccp(0.5,0.5)})
    G_addLb(titleBkg, ccp(self.tx2-10, G_getH(titleBkg)*0.5), getlocal("award"), 20, {anchorCcp=ccp(0.5,0.5)})

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_getPy(titleBkg)-G_getH(titleBkg)-5-80),nil)

    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,80))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local function gotoHandler(tag,object)
        if G_checkClickEnable()==false then
          do
            return
          end
        end
        PlayEffect(audioCfg.mouseClick)
        mainUI:changeToWorld()
        activityAndNoteDialog:closeAllDialog()
        
      end

      self.gotoBtn =GetButtonItem("newUI_btn8.png","newUI_btn8.png","newUI_btn8.png",gotoHandler,3,getlocal("activity_cuikulaxiu_gotoBtn"),28)
      self.gotoBtn:setAnchorPoint(ccp(0.5, 0))
      self.gotoMenu=CCMenu:createWithItem(self.gotoBtn)
      self.gotoMenu:setPosition(ccp(G_VisibleSizeWidth/2,30))
      self.gotoMenu:setTouchPriority(-(self.layerNum-1)*20-8)
      self.bgLayer:addChild(self.gotoMenu) 

      if acCuikulaxiuVoApi:getEndTime()<=base.serverTime then
        self.gotoBtn:setEnabled(false)
        self.descLb:setString(getlocal("activity_cuikulaxiu_contentEnd"))
      else
        self.gotoBtn:setEnabled(true)
        self.descLb:setString(getlocal("activity_cuikulaxiu_content"))
      end

end

function acCuikulaxiuTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acCuikulaxiuVoApi:getPointRewardCfg())
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize
    tmpSize = CCSizeMake(G_SW, 110)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cfg = acCuikulaxiuVoApi:getPointRewardCfg()
    local index = SizeOfTable(cfg)-idx
    local rewardCfg = acCuikulaxiuVoApi:getPointRewardByID(index)
    local reward = FormatItem(rewardCfg)
    local needMedals = acCuikulaxiuVoApi:getNeedPointByID(index)
    local hasMedals = acCuikulaxiuVoApi:getMyPoint()

    local bkgSp1 = G_addSp(cell, ccp(self.tx1, 110), "ac_cklx_cellBkg1.png", {anchorCcp=ccp(0.5,1),childNum=0})
    local bw1 = G_getW(bkgSp1)
    local bh1 = G_getH(bkgSp1)
    G_addWrapLb(bkgSp1, ccp(bw1*0.5, bh1*0.5+2), getlocal("activity_cuikulaxiu_needPoint",{""}), G_getLS(20,18), bw1-10, {anchorCcp=ccp(0.5,0), lbType="center"})
    G_addLb(bkgSp1, ccp(bw1*0.5, bh1*0.5-2), hasMedals.."/"..needMedals, 18, {anchorCcp=ccp(0.5,1)})

    local bkgSp2 = G_addSp(cell, ccp(self.tx2, 110), "ac_cklx_cellBkg2.png", {anchorCcp=ccp(0.5,1),childNum=0})
    local bw2 = G_getW(bkgSp2)
    local bh2 = G_getH(bkgSp2)
    if reward then
        for k,v in pairs(reward) do
           local icon,iconScale = G_getItemIcon(v,80,true,self.layerNum,nil,self.tv)
            icon:setTouchPriority(-(self.layerNum-1)*20-3)
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(100,bh2*0.5)
            bkgSp2:addChild(icon)

            local num = GetTTFLabel("x"..v.num,22/iconScale)
            num:setAnchorPoint(ccp(1,0))
            num:setPosition(icon:getContentSize().width-10,10)
            icon:addChild(num)
        end
    end

    local function onClick(tag,object)
       if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
           PlayEffect(audioCfg.mouseClick)
           
            local function onRequestEnd(fn,data)
              local ret,sData=base:checkServerData(data)
                if(ret==true)then
                    acCuikulaxiuVoApi:addHadRewardTb(index)
                    local recordPoint = self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                    for k,v in pairs(reward) do
                        G_addPlayerAward(v.type,v.key,v.id,v.num)
                    end
                    G_showRewardTip(reward)
                    acCuikulaxiuVoApi:updateShow()
                end
              end
           socketHelper:activityCuikulaxiuPointReward(index,onRequestEnd)
        end 
    end
    local buyItem = GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",onClick,nil,getlocal("daily_scene_get"),22)
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setAnchorPoint(ccp(0.5, 0.5))
    buyBtn:setPosition(bw2-85, bh2*0.5)
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    bkgSp2:addChild(buyBtn)

    if hasMedals>= needMedals then
        buyItem:setEnabled(true)
        if acCuikulaxiuVoApi:getIsHadRewardByID(index)== true then
            buyItem:setEnabled(false)
            buyItem:setVisible(false)
            G_addSp(bkgSp2, ccp(bw2-35, bh2*0.5), "ac_cklx_gou.png", {anchorCcp=ccp(1,0.5),childNum=0})
        end
    else
        buyItem:setEnabled(false)
    end

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end

function acCuikulaxiuTab1:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self.tv=nil
    self.layerNum=nil
    self.gotoMenu =nil
    self = nil
end
