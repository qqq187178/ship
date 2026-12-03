acJtzgTab1 ={}
function acJtzgTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acJtzgTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
        self=nil
    end
end

function acJtzgTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acJtzgTab1:initTableView()
    self:initTitle()
end

function acJtzgTab1:initTitle()
    local vo = acJtzgVoApi:getAcVo()

    local bannerBkg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), "acCND21_banner_v6.png", {anchorCcp=ccp(0.5,1),childNum=0})
    local bw = G_getW(bannerBkg)
    local bh = G_getH(bannerBkg)

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt-24*3600, ccp(G_SW/2, G_SH - 160), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb1:setString(getlocal("ac_jtzg_lab2"))
    timeLb1:setColor(G_ColorBlue)
    timeLb2:setColor(G_attributeColor)

    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 3, "ac_jtzg_tab1_info",{touchNum=9, scale=1})

    local item=FormatItem({jtzg={{jtzg_a1=1, index=1},{jtzg_a2=1, index=2}}}, nil, true)
    local iconBkg_down = G_addSp(bannerBkg, ccp(bw-10, 10), "ac_jtzg_item_bkg.png", {anchorCcp=ccp(1,0)})
    local iconSp = G_addItem(iconBkg_down, self.layerNum, ccp(5, G_getH(iconBkg_down)*0.5), 40, item[1], {isNoBg=true,isShowNum=false,anchorCcp=ccp(0, 0.5)})
    self.jfLb1 = G_addLb(iconBkg_down, ccp(55, G_getH(iconBkg_down)*0.5), item[1].num, 20, {anchorCcp=ccp(0,0.5)})

    local iconBkg_up = G_addSp(bannerBkg, ccp(bw-10, 50), "ac_jtzg_item_bkg.png", {anchorCcp=ccp(1,0)})
    local iconSp = G_addItem(iconBkg_up, self.layerNum, ccp(5, G_getH(iconBkg_up)*0.5), 40, item[2], {isNoBg=true,isShowNum=false,anchorCcp=ccp(0, 0.5)})
    self.jfLb2 = G_addLb(iconBkg_up, ccp(55, G_getH(iconBkg_up)*0.5), item[2].num, 20, {anchorCcp=ccp(0,0.5)})


    self:getTvData()
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-420),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,35))
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv)
    self.tv=tv

    self:updateUI()
end

function acJtzgTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return #self.payTb
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,150)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acJtzgVoApi:getAcVo()
    local cfg=vo.gift[idx+1]
    local cfg_next=vo.gift[idx+2]
    local payCfg=self.payTb[idx+1]

    if cfg==nil or  (cfg.type==2 and self:isShowOther()==false) then
        return cell
    end

    local cellBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_bbw_rank_bkg4.png", CCRect(10, 10, 1, 1), function () end)
    cellBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, 145))
    cellBkg:setAnchorPoint(ccp(0, 0))
    cellBkg:setPosition(10,0)
    cell:addChild(cellBkg)

    local pIdx=idx+1>5 and 5 or idx+1
    local titleBkg = LuaCCSprite:createWithSpriteFrameName("ac_jtzg_title_bkg"..pIdx..".png",function()end)
    titleBkg:setAnchorPoint(ccp(0,1))
    titleBkg:setPosition(5,cellBkg:getContentSize().height-5)
    cellBkg:addChild(titleBkg)

    local titleStr=""
    if cfg_next then
        titleStr=getlocal("ac_xscz_lb1",{cfg.rechargeNum,cfg_next.rechargeNum-1})
    else
        titleStr=getlocal("ac_xscz_lb2",{cfg.rechargeNum})
    end

    local titleLb = GetTTFLabel(titleStr,G_getLS(20,20))
    titleLb:setAnchorPoint(ccp(0,0.5))
    titleLb:setPosition(ccp(5, titleBkg:getContentSize().height*0.5+3))
    titleBkg:addChild(titleLb)

    -- local iconGold=CCSprite:createWithSpriteFrameName("IconGold.png")
    -- iconGold:setAnchorPoint(ccp(0,0.5))
    -- iconGold:setPosition(titleLb:getPositionX()+titleLb:getContentSize().width+5,titleLb:getPositionY())
    -- titleBkg:addChild(iconGold)

    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end

    local iconW=80
    local rdTb=FormatItem(cfg.gift,true,true)
    for k1,v1 in pairs(rdTb) do
        local icon, iconScale = G_getItemIcon(v1, iconW, true, self.layerNum, checkTvScroll)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(10+(iconW+5)*(k1-1),10)
        cellBkg:addChild(icon)
        
        local numLabel = GetTTFLabel("x"..FormatNumber(v1.num), 20/iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width-10, 5)
        icon:addChild(numLabel)
    end

    local function gotoFun(tag,object)
        if checkTvScroll()==true then
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end
    end

    local function drawFun(tag,object)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jtzg and self and self.bgLayer then
                acJtzgVoApi:updata(sData.data.jtzg)
                FormatItem2(sData.data.jtzg.reward,true,true)
                self:updateUI()
            end
        end
        if checkTvScroll()==true then

            local function okFun()
                local isOther=idx+1>#vo.charge and 2 or 1
                local pidx=isOther==2 and idx+1-#vo.charge or idx+1
                socketHelper:jtzg_reward(pidx,isOther,payCfg[1],realSwitchSubTab)
            end

            if playerVoApi:getPlayerAid()==0 then
                local function dfun()
                    okFun()
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),dfun,getlocal("dialog_title_prompt"),getlocal("ac_jtzg_lab1"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
                do return end
            end

            okFun()
        end
    end
    local buyItem
    if payCfg[1]>0 then
        buyItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",drawFun,idx+1,getlocal("ac_allianceshare_lab4",{payCfg[1]}),22)
    else
        buyItem=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",gotoFun,idx+1,getlocal("ac_anniversary2_btn_gocharge"),22)
    end
    buyItem:setAnchorPoint(ccp(1,0))
    local buyBtn = CCMenu:createWithItem(buyItem)
    buyBtn:setPosition(G_VisibleSizeWidth-50,25)
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
    cellBkg:addChild(buyBtn)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acJtzgTab1:getTvData()
    local vo=acJtzgVoApi:getAcVo()
    local payTb=G_clone(vo.charge)
    if self:isShowOther()==true then
        for k2,v2 in pairs(vo.ex) do
            table.insert(payTb,v2)
        end
    end
    self.payTb=payTb
end

function acJtzgTab1:isShowOther()
    if base.thirdPay and base.thirdPay==1 and platCfg.platCfgThirdPayRechargeUrl[G_curPlatName()] and G_isShowThirdPayBtn()==true then
        return true
    end
    return false
end

function acJtzgTab1:updateUI()
    if self.tv then
        local vo=acJtzgVoApi:getAcVo()

        self:getTvData()
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        self.jfLb1:setString(vo.jf1)
        self.jfLb2:setString(vo.jf2)
    end
end

function acJtzgTab1:tick()
    local vo=acJtzgVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end
end


