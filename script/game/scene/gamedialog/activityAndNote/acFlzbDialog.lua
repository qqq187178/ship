acFlzbDialog=commonDialog:new()

function acFlzbDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,
        layerTab4=nil,

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,
        acTab4=nil,
    }
    setmetatable(nc,self)
    self.__index=self
    self.titleSize = 20
    self.btnLayerNum = 15
    spriteController:addPlist("public/vipShop2Images.plist")
    spriteController:addTexture("public/vipShop2Images.pvr.ccz")
    G_ap("public/aczjdz_new")
    G_ap("public/acXsdh/acXsdh")
    G_ap("public/supplyShop/supplyShopImages")
   
    return nc
end

function acFlzbDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         self.btnY=G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-350
         if index==0 then
            tabBtnItem:setPosition(100,self.btnY)
         elseif index==1 then
            tabBtnItem:setPosition(248,self.btnY)
         elseif index==2 then
            tabBtnItem:setPosition(394,self.btnY)
         elseif index==3 then
            tabBtnItem:setPosition(540,self.btnY)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end

function acFlzbDialog:initView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-14)
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-13)
    end

    local bkgSp=G_addSp_noPlist(self.bgLayer, "public/acFlzbBkg2.jpg", ccp(G_SW*0.5,G_SH-80), {anchorCcp=ccp(0.5,1),touchNum=11})

    -- 屏蔽层
    local forbidY = self.btnY - 25
    local topForbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    topForbidBg:setTouchPriority(-(self.layerNum-1)*20-12)
    topForbidBg:setContentSize(CCSizeMake(G_SW,G_SH-forbidY))
    topForbidBg:setVisible(false)
    topForbidBg:setAnchorPoint(ccp(0,0))
    topForbidBg:setPosition(0, forbidY)
    self.bgLayer:addChild(topForbidBg)

    local vo=acFlzbVoApi:getAcVo()
    local cfg=vo.acCfg

    -- info
    local bkg=G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, G_SH-80), "acHhjj_kuang3.png", CCRect(15,23,1,1), CCSizeMake(G_SW-40, 52), {anchorCcp=ccp(0.5,1), childNum=10} )
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)
    bkg:setOpacity(1)
    G_addAcTime(bkg, vo.st, vo.acEt, ccp(320, bkgH - 15), {anchorCcp=ccp(0.5,0.5), type=1, fsize=18,fColor=G_ColorWhite})
    G_addInfoBtn(bkg, self.layerNum+2, ccp(bkgW - 35, bkgH - 25), 6, "ac_flzb_info",{touchNum=5, scale=0.8, paramTb={{},{},{cfg.buyLimit}}})

    -- left
    local bkg2=G_addSp(self.bgLayer, ccp(10, G_SH-250), "acFlzb_lbBkg.png", {anchorCcp=ccp(0,1), childNum=100})
    local bw2=G_getW(bkg2)
    local bh2=G_getH(bkg2)
    self.lvLb=G_addLb(bkg2, ccp(bw2*0.5, 55), vo.curLv, 30, {anchorCcp=ccp(0.5,0.5), childNum=2})
    G_addSp(bkg2,ccp(bw2*0.5,25),"acFlzb_djcd.png",{anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(bkg2, ccp(bw2*0.5, 25), "LV", G_getLS(22,18), bw2-10, {anchorCcp=ccp(0.5,0.5), lbType="center"})

    -- skin
    local showSkinId = cfg.baseSkinId[1]
    local pic=baseSkinCfg[showSkinId].pic
    local kx=G_SW-130
    local baseSp = G_addSp(bkgSp, ccp(kx-30, G_getH(bkgSp)*0.5), pic, {anchorCcp=ccp(0.5,0.5), scale=1.5})
    if showSkinId == 16 then
        baseSp:setScale(1.25)
    end
    -- 加个效果预览
    local skinCfg = baseSkinVoApi:getSkinCfgById(showSkinId)
    if skinCfg.id then
        G_getMainBuildAddSkin(skinCfg.id, baseSp)
    end

    local function clkFun()
        local sd=acFlzbSkinDialog:new(cfg.baseSkinId)
        local dialog= sd:init(self.layerNum+3)
    end
    -- G_addBtn(bkgSp, self.layerNum, ccp(kx, 10), getlocal("alliance_list_check_info"), "ac_common_btn5.png", "ac_common_btn6.png", clkFun, {anchorCcp=ccp(0.5,0)})
    G_addBtn(bkgSp, self.layerNum, ccp(kx+50, 80), "", "acFlzb_fdj.png", "acFlzb_fdj.png", clkFun, {anchorCcp=ccp(0.5,0),touchNum=13})

    local function unlockFun()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFlzbUnlockDialog"
        local sd = acFlzbUnlockDialog:new()
        local dialog = sd:init(self.layerNum+3,CCSizeMake(540,500),self)
        sceneGame:addChild(dialog,self.layerNum+3)
    end
    local unlockStr = getlocal("ac_flzb_unlock")
    if vo and vo.rf == 1 then
        unlockStr = getlocal("backstage30650")
    end
    local unlockBtn = G_addBtn(bkgSp, self.layerNum, ccp(kx, 10), unlockStr, "newUI_btn4.png", "newUI_btn4.png", unlockFun, {anchorCcp=ccp(0.5,0),touchNum=13})
    if vo and vo.rf == 1 then
        unlockBtn:setEnabled(false)
    end

    local function jlylFun()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFlzbRewardDialog"
        local sd = acFlzbRewardDialog:new()
        local dialog = sd:init(self.layerNum+3,CCSizeMake(540,500),self,{getlocal("ac_flzb_prize2"),getlocal("ac_flzb_prize")},FormatItem(cfg.r2ShowList2,nil,true),FormatItem(cfg.r2ShowList,nil,true))
        sceneGame:addChild(dialog,self.layerNum+3)
    end
    G_addBtn(bkgSp, self.layerNum, ccp(50, 150), "", "acFlzb_reward.png", "acFlzb_reward.png", jlylFun, {anchorCcp=ccp(0.5,0.5),touchNum=13})

    -- pro
    G_addWrapLb(bkgSp, ccp(100, 25), getlocal("ac_flzb_lb4"), G_getLS(20,16), 360, {anchorCcp=ccp(0,0.5),fColor=G_ColorBlue})

    local mnum=math.min(vo.curLv+1, #vo.acCfg.rewardList)
    local maxNum=vo.acCfg.rewardList[mnum].needScore
    local curNum=vo.jfNum
    curNum=math.min(curNum, maxNum)
    local timeStr=curNum.."/"..maxNum
    self.bkgSp2,self.proSp2,self.proLb2=G_addPro(bkgSp, ccp(100,50), "acFlzb_pro.png", "acFlzb_proBkg.png", curNum, maxNum, {anchorCcp=ccp(0,0.5), childNum=2, proStr=timeStr})
    self.proLb2:setColor(ccc3(106,143,215))
    self.proLb2:setFontSize(G_getLS(20,16))

    local rd={}
    rd.p={}
    rd.p[1]={}
    rd.p[1]["p5995"]=1
    local item1=FormatItem(rd, true, true)[1]
    local goldIcon=G_addItem(bkgSp, self.layerNum+1, ccp(100, 80), 50, item1, {anchorCcp=ccp(0,0.5), touchNum=13, isHideInfoPanelNum=true, isNoBg=true})
    local itemNum=bagVoApi:getItemNumId(5995)
    self.hasLb=G_addLb(bkgSp, ccp(150, 80), itemNum, G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
end

function acFlzbDialog:initTableView( ... )
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.flzb then
            acFlzbVoApi:updateData(sData.data.flzb) 
            self:initView()
        end
    end
    socketHelper:flzb_refresh(realSwitchSubTab)
end

function acFlzbDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self:getDataByIdx(idx+1)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
        end
    end
    callBack()
end

function acFlzbDialog:hideTabAll()
    for i=1,4 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acFlzbDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acFlzbDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acFlzbTab1:new()
      elseif(tabType==2)then
        tab=acFlzbTab2:new()
      elseif(tabType==3)then
        tab=acFlzbTab3:new()
      else
        tab=acFlzbTab4:new()
      end
      self["acTab"..tabType]=tab
      self["layerTab"..tabType]=tab:init(self.layerNum,self)
      self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1,4 do
      if(i==tabType)then
        if(self["layerTab"..i]~=nil)then
          self["layerTab"..i]:setPosition(ccp(0,0))
          self["layerTab"..i]:setVisible(true)
                if self["acTab"..tabType].updateUI then
                    self["acTab"..tabType]:updateUI()
                end
        end
      else
        if(self["layerTab"..i]~=nil)then
          self["layerTab"..i]:setPosition(ccp(999333,0))
          self["layerTab"..i]:setVisible(false)
        end
      end
    end
end

function acFlzbDialog:tick()
    if acFlzbVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,4 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function acFlzbDialog:updatePro()
    if self.proSp2 and self.proLb2 then
        local vo=acFlzbVoApi:getAcVo()
        local mNum=math.min(vo.curLv+1, #vo.acCfg.rewardList)
        local maxNum=vo.acCfg.rewardList[mNum].needScore
        local curNum=vo.jfNum
        curNum=math.min(curNum, maxNum)
        local timeStr=curNum.."/"..maxNum
        self.proSp2:setScaleX(curNum/maxNum)
        self.proLb2:setString(timeStr)

        local itemNum=bagVoApi:getItemNumId(5995)
        self.hasLb:setString(itemNum)

        self.lvLb:setString(vo.curLv)
    end
end

function acFlzbDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
end

function acFlzbDialog:refreshIconTipVisible()
end

function acFlzbDialog:dispose()
    spriteController:removePlist("public/vipShop2Images.plist")
    spriteController:removeTexture("public/vipShop2Images.pvr.ccz")
    G_rp("public/aczjdz_new")
    G_rp("public/acXsdh/acXsdh")
    G_rp("public/supplyShop/supplyShopImages")
    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end
    if self.acTab3 then
        self.acTab3:dispose()
    end
    if self.acTab4 then
        self.acTab4:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    self.layerTab4=nil
    
    self.acTab1=nil
    self.acTab2=nil
    self.acTab3=nil
    self.acTab4=nil
end
