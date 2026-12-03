heroMinisterTab1 ={}
function heroMinisterTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.curMinisterVo=nil
    self.curTabIdx=1
    return nc;
end

function heroMinisterTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function heroMinisterTab1:initTableView()
    self.tvW=G_SW
    self.tvH=G_SH-130
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, self.tvLen)
end

function heroMinisterTab1:tvHandler(cell,idx,cellH)
    local allVo=heroMinisterVoApi:getAllMinisterVo()
    self.curMinisterVo=self.curMinisterVo or allVo[1]
    self.curMinisterVo=heroMinisterVoApi:getMinisterVoByMid(self.curMinisterVo.mid)

    local vo=self.curMinisterVo
    local starNum = vo.starNum
    local sxTb = vo.sxTb
    local tfIdTb = vo.tfIdTb

    G_addSp_noPlist(cell, "public/minister_bkg.jpg", ccp(0,self.tvH), {anchorCcp=ccp(0,1), layerNum=self.layerNum, touchNum=3})

    if vo.quality==3 then
        G_addOneEff(cell, ccp(209,self.tvH-12-200), 14, "hm_eff_c",{delay=0.1,isblend=true,scale=2.2})
    end

    local function showInfo()
        heroMinisterVoApi:showSXInfo(self.layerNum+1, self.curMinisterVo)
    end
    G_addSp(cell, ccp(0,self.tvH-12), vo.cfg.icon1, {anchorCcp=ccp(0,1)})
    G_addSp(cell, ccp(20,self.tvH-35), "minister_q"..vo.quality..".png", {anchorCcp=ccp(0,1)})

    -- base info
    local sx=320
    local sy=self.tvH-25
    local colorTb={G_ColorEquipBlue, G_ColorEquipPurple, G_ColorEquipOrange}
    G_addSp(cell, ccp(sx, sy), "minister_t"..vo.type..".png", {anchorCcp=ccp(1,0.5), scale=0.6})
    local nameLb=G_addWrapLb(cell, ccp(sx, sy), getlocal(vo.name), G_getLS(22,18), 280, {anchorCcp=ccp(0,0.5), fColor=colorTb[vo.quality]})
    sy=G_getPy(nameLb)-G_getH(nameLb)-5
    local qdNum=heroMinisterVoApi:getQD(vo)
    local qdLb=G_addLb(cell, ccp(430, sy), getlocal("alliance_boss_degree", {qdNum}), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})

    -- star
    for i=1,vo.maxStar do
        local sx=320+(i-1)*20
        local scale=0.6
        if i<=starNum then
            G_addSp(cell, ccp(sx,sy), "StarIcon.png", {anchorCcp=ccp(0,0.5), scale=scale})
        else
            G_addSp(cell, ccp(sx,sy), "starIconEmpty.png", {anchorCcp=ccp(0,0.5), scale=scale})
        end
    end

    sy=sy-30
    local lb=G_addLb(cell, ccp(sx, sy), getlocal("heroMiniSter_lb23"), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    local lbx=G_getPx(lb)+G_getW(lb)
    if vo.bid and tonumber(vo.bid)~=0 then
        local bName=getlocal(ministerCfg.buildingList[vo.bid].name)
        G_addLb(cell, ccp(lbx, sy), bName, G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    else
        G_addLb(cell, ccp(lbx, sy), getlocal("heroMiniSter_lb24"), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    end
    -- pro
    sy=sy-30
    G_addSp(cell, ccp(self.tvW-80, sy-30), "minister_infoBtn1.png", {anchorCcp=ccp(0.5, 0.5), scale=1.5, layerNum=self.layerNum, callFun=showInfo})
    local index=1
    for k,v in pairs(sxTb) do
        self:getPro(cell, index, k, v, vo.maxSxNum, sx, sy)
        index=index+1
        sy=sy-15
    end

    -- tian fu
    sy=sy-118
    local lb=G_addLb(cell, ccp(sx, sy), getlocal("heroMiniSter_lb18"), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
    local function clkTFFun(a,b,tag)
        heroMinisterVoApi:showTFInfo(self.layerNum, self.curMinisterVo, tag)
    end

    local bgTb={"greenBg.png", "blueBg.png", "redBg.png"}
    local mid=G_getLS(20,10)
    local scale=0.8
    local tfW=80
    for k,v in pairs(tfIdTb) do
        local cfg=ministerCfg.buffEffectList[v]
        local iconbg=bgTb[cfg.attrType]
        local lx=sx+G_getW(lb)+mid+(k-1)*(tfW+20)
        -- local bkg=G_addSp(cell, ccp(lx,sy), iconbg, {anchorCcp=ccp(0,0.5), scale=scale})
        local sp=G_addSp(cell, ccp(lx,sy), cfg.icon, {layerNum=self.layerNum, touchNum=5, callFun=clkTFFun, anchorCcp=ccp(0,0.5), tag=k, scale=scale})
        sp:setScale(tfW/G_getW(sp))
        -- local lvLb=G_addLb(cell, ccp(lx+tfW-2, sy-tfW*0.5), G_LV()..vo.lv, 22, {anchorCcp=ccp(1,0)})
    end

    local function callBack( ... )
        self:updateUI()
    end

    sy=sy-tfW
    if vo.isHave==true then
        local function clkSkillStoreFun()
            heroMinisterVoApi:showSkillStoreDialog(self.layerNum+1, self.curMinisterVo, callBack)
        end
        -- skill
        local lb2=G_addLb(cell, ccp(sx, sy), getlocal("heroMiniSter_lb19"), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
        local function clkSkillFun()
            local function callBack( ... )
                self.curMinisterVo=heroMinisterVoApi:getMinisterVoByMid(self.curMinisterVo.mid)
                self:updateUI()
            end
            heroMinisterVoApi:showSkillInfoDialog(self.layerNum+1, vo.skillId, callBack, self.curMinisterVo.mid)
        end

        if vo.skillId then
            local cfg=ministerCfg.buffEffectList[vo.skillId]
            local iconbg="minister_skill_bkg"..cfg.attrType..".png"
            local lx=sx+G_getW(lb2)+mid
            G_addSp(cell, ccp(lx,sy), iconbg, {anchorCcp=ccp(0,0.5), scale=scale})
            G_addSp(cell, ccp(lx,sy), cfg.icon, {layerNum=self.layerNum, touchNum=5, callFun=clkSkillFun, anchorCcp=ccp(0,0.5), scale=scale})
            local lvLb=G_addLb(cell, ccp(lx+tfW-2, sy-tfW*0.5), G_LV()..vo.skillLv, 22, {anchorCcp=ccp(1,0)})
        else
            local iconbg="minister_skillBkg_hui.png"
            G_addSp(cell, ccp(sx+G_getW(lb2)+mid,sy), iconbg, {anchorCcp=ccp(0,0.5), scale=scale})
            G_addSp(cell, ccp(sx+G_getW(lb2)+mid+20,sy), "minister_plus2.png", {layerNum=self.layerNum, touchNum=5, callFun=clkSkillStoreFun, anchorCcp=ccp(0,0.5)})
        end

        -- skillStore
        G_addSp(cell, ccp(sx+G_getW(lb2)+mid+(tfW+20),sy), "minister_ck.png", {layerNum=self.layerNum, touchNum=5, callFun=clkSkillStoreFun, anchorCcp=ccp(0,0.5), scale=1.2})

        -- lv
        local function levelFun()
            self:updateUI()
        end
        sy=sy-tfW+5
        local lvLb=G_addLb(cell, ccp(sx, sy), getlocal("heroMiniSter_lb25",{G_LV()..vo.lv}), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
        local function levelUpFun(a,b,tag)
            if heroMinisterVoApi:canLevelStar(vo)==true then
                heroMinisterVoApi:showLevelUpDialog(self.layerNum+1, self.curMinisterVo.mid, levelFun)
            elseif heroMinisterVoApi:canLevelUp(vo)==true then
                heroMinisterVoApi:showLevelUpDialog(self.layerNum+1, self.curMinisterVo.mid, levelFun)
            end
        end
        local btnStr=nil
        if heroMinisterVoApi:canLevelStar(vo)==true then
            btnStr=getlocal("heroMiniSter_lb10")
        elseif heroMinisterVoApi:canLevelUp(vo)==true then
            btnStr=getlocal("heroMiniSter_lb9")
        end
        if btnStr then
            G_addBtn(cell, self.layerNum, ccp(self.tvW-20, sy), btnStr, "minister_btn1.png", "minister_btn2.png", levelUpFun, {touchNum=5, anchorCcp=ccp(1,0.5)})
        end
    else
        self:initGetInfo(cell, vo, sy)
    end
    
    -- tab btn
    local function clkTabFun(a,b,tag)
        print("clkTabFun", self.curTabIdx, tag)
        if tag==self.curTabIdx then
            do return end
        end
        self.curTabIdx=tag
        self:updateUI()
    end

    sy=self.tvH-490
    local btnW=140
    for i=1,4 do
        local opacity1=self.curTabIdx==i and 255 or 0
        local opacity2=self.curTabIdx==i and 0 or 255
        local btnX=40+(i-1)*btnW
        local btn1=G_addSp(cell, ccp(btnX,sy), "minister_tabBtn1.png", {layerNum=self.layerNum, touchNum=3, callFun=clkTabFun, anchorCcp=ccp(0,0.5), opacity=opacity1, tag=i})
        local btn2=G_addSp(cell, ccp(btnX,sy), "minister_tabBtn2.png", {layerNum=self.layerNum, touchNum=3, callFun=clkTabFun, anchorCcp=ccp(0,0.5), opacity=opacity2, tag=i})
        local btnLb=G_addWrapLb(cell, ccp(btnX+2, sy), getlocal("heroMiniSter_tab_"..i), G_getLS(20,18), btnW-4, {anchorCcp=ccp(0,0.5), lbType="center"})
    end

    -- tv2 
    self.tvH2=sy-55
    local function getCellHFun()
        local curType=self.curTabIdx-1
        if curType>0 then
            curType=4-curType
        end
        local voTb=heroMinisterVoApi:getAllMinisterVo(curType)
        local cardH=180
        local totalH=(math.ceil(#voTb/4))*cardH
        return math.max(totalH,self.tvH2)
    end
    local function callFun(cell2,idx2,cellH2)
        self:tvHandler2(cell2,idx2,cellH2)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv2 = G_addTv(cell, ccp(10,20), self.layerNum, CCSizeMake(G_SW-20, self.tvH2), callFun, callFun2, 100, 1, {getCellHFun=getCellHFun})
end

function heroMinisterTab1:initGetInfo(cell, vo, sy)
    local curNum=heroMinisterVoApi:getBagNum(vo.fid)
    local maxNum=ministerCfg.mFragmentList[vo.fid].needNums
    local quality=ministerCfg.mFragmentList[vo.fid].quality
    local spId="p"..(quality+1)
    local wnNum=heroMinisterVoApi:getBagNum(spId) --万能碎片
    local sx=self.tvW*0.7
    
    local rd={}
    rd.minister={}
    rd.minister[1]={}
    rd.minister[1][vo.fid]=1
    local item=FormatItem(rd, true, true)[1]
    G_addItem(cell, self.layerNum, ccp(sx-22, sy-10), 35, item, {anchorCcp=ccp(1,0.5), touchNum=5, isHideInfoPanelNum=true})
    -- G_addSp(cell, ccp(sx-22, sy-10), "minister_sp_small.png", { anchorCcp=ccp(1,0.5)})
    local numLb=G_addLb(cell, ccp(sx-20, sy-10), FormatNumber(curNum).."/"..FormatNumber(maxNum), 20, {anchorCcp=ccp(0,0.5)})
    local btnStr=""
    if curNum>=maxNum then
        btnStr=getlocal("heroMiniSter_lb12")
        numLb:setColor(G_ColorWhite)
    else
        btnStr=getlocal("heroMiniSter_lb61")
        numLb:setColor(G_ColorRed)
    end

    local function clkFun()
        if curNum>=maxNum then
            local function getDataback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    heroMinisterVoApi:updateData(sData)
                    self:updateUI()

                    local tipStr=getlocal("heroMiniSter_lb49", {getlocal(vo.name)})
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28,nil,nil)
                end
            end
            socketHelper:minister_upgrade(vo.mid, getDataback)
        else
            heroVoApi:showHeroGetDialog(self.layerNum+1, 2)
        end
    end
    G_addBtn(cell, self.layerNum, ccp(sx,sy-60), btnStr, "minister_btn1.png", "minister_btn2.png", clkFun, {touchNum=5, anchorCcp=ccp(0.5,0.5)})

    -- local function showDHFun( ... )
    --     if wnNum<1 then
    --         smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroMiniSter_lb36"),30,nil,true)
    --         return
    --     end
    --     local function callBack()
    --         self:updateUI()
    --     end
    --     heroMinisterVoApi:showDHDialog(self.layerNum+1, vo, callBack)
    -- end

    -- if curNum<maxNum and wnNum>0 then
    --     G_addSp(cell, ccp(sx+80,sy-60), "minister_sp_small.png", {anchorCcp=ccp(0,0.5), layerNum=self.layerNum+1, callFun=showDHFun})
    -- end
end

function heroMinisterTab1:tvHandler2(cell,idx,cellH)
    local curType=self.curTabIdx-1
    if curType>0 then
        curType=4-curType
    end
    local function clkCardFun(a,b,tag)
        if self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then
            local allVo=heroMinisterVoApi:getAllMinisterVo(curType)

            if self.curMinisterVo.name==allVo[tag].name then
                do return end
            end

            self.curMinisterVo=allVo[tag]
            self:updateUI(true)
        end
    end
    local voTb=heroMinisterVoApi:getAllMinisterVo(curType)
    local cardW=150
    local cardH=180
    for k,v in pairs(voTb) do
        local x=(k-1)%4
        local y=math.ceil(k/4)-1
        local cardSp,selectSp=heroMinisterVoApi:getCard(cell, ccp(12+x*cardW, cellH-y*cardH-12), v, self.layerNum, clkCardFun, k)
        if v.name==self.curMinisterVo.name then
            selectSp:setVisible(true)
        end
    end

    if #voTb<1 then
        G_addWrapLb(cell, ccp(20, self.tvH2*0.5), getlocal("heroMiniSter_lb63"), G_getLS(22,18), 600, {anchorCcp=ccp(0,0.5), lbType="center"})
    end
end

function heroMinisterTab1:getPro(cell, idx, pName, baseNum, maxNum, sx, sy)
    local bkgH=30
    local bkg=G_addScale9Sp(cell, ccp(sx, sy-bkgH*idx), "new_content_black.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW-sx-10,bkgH), {anchorCcp=ccp(0,0), opacity=0} )
    
    local nameStr=getlocal("heroMiniSter_property_"..pName)..baseNum
    local nameLb=G_addLb(bkg, ccp(0, 15), nameStr, G_getLS(20,16), {anchorCcp=ccp(0,0)})

    local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("minister_pro"..idx..".png"));
    loadingProgress:setType(kCCProgressTimerTypeBar);
    loadingProgress:setMidpoint(ccp(0,0));
    loadingProgress:setBarChangeRate(ccp(1,0));
    loadingProgress:setAnchorPoint(ccp(0,0.5));
    loadingProgress:setPercentage(baseNum/maxNum*100);
    loadingProgress:setPosition(0, 5);
    bkg:addChild(loadingProgress,5)

    local loadingBg = CCSprite:createWithSpriteFrameName("minister_proBkg.png");
    loadingBg:setAnchorPoint(ccp(0,0.5));
    loadingBg:setPosition(0, 5);
    bkg:addChild(loadingBg,4);
end

function heroMinisterTab1:updateUI(noReset)
    if self and self.tv then
        local recordPoint=self.tv2:getRecordPoint()
        self.tv:reloadData()
        if noReset==true then
            self.tv2:recoverToRecordPoint(recordPoint)
        end
    end
end

function heroMinisterTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
