acJtzgTab2 ={}
function acJtzgTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acJtzgTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acJtzgTab2:initTableView()
    self:initTitle()
end

function acJtzgTab2:initTitle()
    local vo = acJtzgVoApi:getAcVo()

    local bannerBkg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), "ac_jtzg_banner_tab2.png", {anchorCcp=ccp(0.5,1),childNum=0})
    local bw = G_getW(bannerBkg)
    local bh = G_getH(bannerBkg)

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt-24*3600, ccp(G_SW/2, G_SH - 160), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb1:setString(getlocal("ac_jtzg_lab3"))
    timeLb1:setColor(G_ColorBlue)
    timeLb2:setColor(G_attributeColor)

    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 2, "ac_jtzg_tab2_info",{touchNum=9, scale=1})

    local item=FormatItem({jtzg={{jtzg_a1=1, index=1},{jtzg_a2=1, index=2}}}, nil, true)
    local iconBkg_down = G_addSp(bannerBkg, ccp(bw-10, 10), "ac_jtzg_item_bkg.png", {anchorCcp=ccp(1,0)})
    local iconSp = G_addItem(iconBkg_down, self.layerNum, ccp(5, G_getH(iconBkg_down)*0.5), 40, item[1], {isNoBg=true,isShowNum=false,anchorCcp=ccp(0, 0.5)})
    self.jfLb1 = G_addLb(iconBkg_down, ccp(55, G_getH(iconBkg_down)*0.5), item[1].num, 20, {anchorCcp=ccp(0,0.5)})

    self.len=#vo.shopList
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-420),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,35))
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv)
    self.tv=tv

    self:updateUI()
end

function acJtzgTab2:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return self.len
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth,150)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cellH=145
    local bkg1 = LuaCCScale9Sprite:createWithSpriteFrameName("ac_jtzg_shop_list.png",CCRect(10, 10, 2, 2),function ()end)
    bkg1:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,cellH))
    bkg1:setAnchorPoint(ccp(0,0))
    bkg1:setPosition(ccp(10,0))
    cell:addChild(bkg1)

    local vo=acJtzgVoApi:getAcVo()
    local shopTb=vo.shopList[idx+1]
    local reward = FormatItem(shopTb.reward,true,true)[1]

    local picIcon,scale =G_getItemIcon(reward,80,true,self.layerNum,function()end)
    picIcon:setAnchorPoint(ccp(0,0.5))
    picIcon:setTouchPriority(-(self.layerNum-1) * 20 - 2)
    picIcon:setPosition(30,cellH*0.5)
    cell:addChild(picIcon)
    local iconNum = reward.num
    local iconLabel = GetTTFLabel("x"..iconNum,25)
    iconLabel:setAnchorPoint(ccp(1,0))
    iconLabel:setPosition(ccp(picIcon:getContentSize().width-4,4))
    picIcon:addChild(iconLabel,1)
    iconLabel:setScale(1/scale)

    local fsize=G_getLS(22,14)
    local nameStr=reward.name..getlocal("ac_allianceshare_lab11",{shopTb.limit-vo.shop[idx+1],shopTb.limit})
    local titleLb1 =GetTTFLabelWrap(nameStr,fsize,CCSizeMake(330,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb1:setAnchorPoint(ccp(0,0.5))
    titleLb1:setPosition(120, cellH*0.7)
    titleLb1:setColor(G_ColorBlue)
    cell:addChild(titleLb1)

    local descLb1 =GetTTFLabelWrap(getlocal(reward.desc),fsize,CCSizeMake(330,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLb1:setAnchorPoint(ccp(0,0.5))
    descLb1:setPosition(120, cellH*0.35)
    cell:addChild(descLb1)

    ---------------

    local award=FormatItem( {jtzg={{jtzg_a1=1}}} )[1]
    local qiuPiaoSp = LuaCCSprite:createWithSpriteFrameName(award.pic,function()end)
    qiuPiaoSp:setScale(0.5)
    qiuPiaoSp:setAnchorPoint(ccp(1,0.5))
    qiuPiaoSp:setPosition(ccp(G_VisibleSizeWidth-95,cellH*0.7))
    cell:addChild(qiuPiaoSp)

    local hasLb = GetTTFLabel(shopTb.price,22)
    hasLb:setAnchorPoint(ccp(0,0.5))
    hasLb:setPosition(ccp(qiuPiaoSp:getPositionX(), qiuPiaoSp:getPositionY()))
    cell:addChild(hasLb)

    local function buyHandler(tag)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then

            local vo=acJtzgVoApi:getAcVo()
            local shopTb=vo.shop[tag]
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.jtzg and self and self.bgLayer then
                    acJtzgVoApi:updata(sData.data.jtzg)
                    FormatItem2(sData.data.jtzg.reward,true,true)
                    self:updateUI()
                end
            end
            socketHelper:jtzg_exchange(tag,1,realSwitchSubTab)
        end
    end
    local buyItem=GetButtonItem("newUI_btn6.png","newUI_btn6.png","newUI_btn6.png",buyHandler,idx+1,getlocal("activity_loversDay_tab2"),22)
    -- buyItem:setScale(0.8)
    buyItem:setAnchorPoint(ccp(1,0))
    local buyBtn=CCMenu:createWithItem(buyItem);
    buyBtn:setTouchPriority(-(self.layerNum-1)*20-2);
    buyBtn:setPosition(ccp(G_VisibleSizeWidth-20,25))
    cell:addChild(buyBtn)

    local dnum=shopTb.limit-vo.shop[idx+1]
    if vo.jf1<shopTb.price or dnum<1 then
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

function acJtzgTab2:updateUI(isNoResetTv)
    if self.jfLb1 then
        local vo=acJtzgVoApi:getAcVo()
        self.jfLb1:setString(vo.jf1)
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acJtzgTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
