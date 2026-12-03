sioBossSkillTrunSD=smallDialog:new()

function sioBossSkillTrunSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function sioBossSkillTrunSD:dispose()
    sioFightVoApi:checkShowSelectSkillDialog(self.oldGetNum==3 and 3 or 2)
    base.allShowedCommonDialog=base.allShowedCommonDialog-1
end

function sioBossSkillTrunSD:init(layerNum, getNum)
    sioFightVoApi:getFgithVo():pause()
    self.layerNum=layerNum
    self.getNum=getNum
    self.oldGetNum = getNum
    self.isTouch=true
    self.isUseAmi=true
    self.thisW=G_SW
    self.thisH=700

    local function nilFunc()
    end
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer:setPosition(G_SW*0.5, G_SH*0.5)
    self.bgSize=CCSizeMake(self.thisW,self.thisH)
    self.bgLayer:setContentSize(self.bgSize)
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer:setOpacity(0)

    sceneGame:addChild(self.dialogLayer,layerNum)
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)

    local getSkillCfgTb,getMaxSkillNum = sioSelectSkillVoApi:getSelectBossSkillList()
    self.getNum = math.min(getMaxSkillNum, self.getNum)
    if self.getNum<1 then
        self:close()
        return
    end

    G_addScale9Sp(self.dialogLayer, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp = ccp(0,0), childNum=1, layerNum = self.layerNum})

    self:show()

    local titleBkg=G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH*0.5+100), "zjdmx_fight_boss_skill_bkg.png", {anchorCcp = ccp(0.5, 0.5)})
    G_addWrapLb(titleBkg, ccp(160, G_getH(titleBkg)-35), getlocal("zjdmx_fight_boss_skill_title"), G_getLS(22, 18), 230, {anchorCcp = ccp(0, 0.5), lbType = "center"})

    local posTb = {{134, 770}, {227, 770}, {320, 770}, {412, 770}, {505, 770}, {505, 677}, {505, 585}, {505, 492}, {505, 400}, {412, 400}, {320, 400}, {227, 400}, {134, 400}, {134, 492}, {134, 585}, {134, 677}}
    for i=1,16 do
        posTb[i][1] = posTb[i][1] - 48
        posTb[i][2] = posTb[i][2] - 310
        local skillBkg=G_addSp(titleBkg, ccp(posTb[i][1], posTb[i][2]), "zjdmx_skill_select_iconBkg.png", {anchorCcp = ccp(0.5, 0.5), scale=0.8})
        local icon = G_addSp(skillBkg, G_getC(skillBkg), "zjdmx_skill_icon_s"..getSkillCfgTb[i].sType..".png", {anchorCcp = ccp(0.5, 0.5), scale=0.8})
        icon:setScale(100/math.max(G_getW(icon), G_getH(icon)))
    end
    local cfg = sioFightVoApi:getCfg()
    local skillIdxTb = G_getRandomNumTb(1, 16, self.getNum)
    local selectSpTb = {}
    local skillCfgTb = {}
    table.sort(skillIdxTb, function(a,b)
        return a<b
    end)

    for k,v in pairs(skillIdxTb) do
        local playerSkillVoTb=sioFightVoApi:getPlayerVo():getCurSkillList()
        local newSkillCfg = getSkillCfgTb[v]
        local sp = G_addSp(titleBkg, ccp(posTb[v][1], posTb[v][2]), "zjdmx_fight_boss_skill_select.png", {anchorCcp = ccp(0.5, 0.5), scale=0.8})
        table.insert(selectSpTb, sp)
        sp:setVisible(false)

        local lvSkillCfg
        -- 如果有跟玩家相同的技能id，给变成要升级的技能id
        for k2,v2 in pairs(playerSkillVoTb) do
            if newSkillCfg.sType==v2.cfg.sType and v2.cfg.nextLevel then
                lvSkillCfg=cfg.skillList[v2.cfg.nextLevel]
                local playerVo=sioFightVoApi:getPlayerVo()
                playerVo:selectSkill(lvSkillCfg)
            end
        end
        if lvSkillCfg==nil then
            lvSkillCfg=newSkillCfg
        end
        table.insert(skillCfgTb, lvSkillCfg)
    end
    self.skillCfgTb = skillCfgTb
    local sdMenu,sdBtn,lb
    local function sdFun()
        sdBtn:setPosition(99999,99999)
        G_addWrapLb(titleBkg, ccp(10, -80), getlocal("zjdmx_fight_boss_skill_tips"), 20, G_getW(titleBkg)-20, {anchorCcp = ccp(0, 0.5), lbType = "center"})
        base:addNeedRefresh(self)
        self.effOverSp = G_addScale9Sp(self.dialogLayer, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {opacity=1, anchorCcp = ccp(0,0), childNum=1, layerNum = self.layerNum+1, touchNum=10, callFun=function()
            if self.effOverSp then
                self.effOverSp:removeFromParentAndCleanup(true)
                self.effOverSp = nil
                base:removeFromNeedRefresh(self) --停止刷新
                self.pathTb = {}
                for k,v in pairs(self.selectSpTb) do
                    v:setVisible(true)
                end
                self:initSure()
            end
        end})
    end
    sdMenu,sdBtn,lb = G_addBtn(titleBkg, self.layerNum, ccp(G_getW(titleBkg)*0.5, -80), getlocal("zjdmx_fight_boss_skill_goto"), "zjdmx_btn_yellow.png", "zjdmx_btn_yellow.png", sdFun, {anchorCcp=ccp(0.5, 1), touchNum=5})
    lb:setColor(ccc3(37,57,64))

    local rIdx = 3
    local playerImg=G_addSp(titleBkg, ccp(G_getW(titleBkg)*0.5, G_getH(titleBkg)*0.45), "zjdmxPlayer"..rIdx..".png", {anchorCcp = ccp(0.5, 0.5), childNum=0})
    local tb = zjdmxVoApi:getShipPicTb()[rIdx]
    if tb and #tb>0 then
        G_addSp(playerImg, G_getC(playerImg), tb[1], {anchorCcp = ccp(0.5, 0.5), childNum=1})
        G_addSp(playerImg, G_getC(playerImg), tb[2], {anchorCcp = ccp(0.5, 0.5), childNum=1})
        G_addSp(playerImg, G_getC(playerImg), tb[3], {anchorCcp = ccp(0.5, 0.5), childNum=1})
        G_addSp(playerImg, G_getC(playerImg), tb[4], {anchorCcp = ccp(0.5, 0.5), childNum=1})
    end

    self.selectSpTb = selectSpTb
    self.titleBkg = titleBkg
    self.pathTb = G_clone(posTb)
    local lidx = 1
    for i=1,#skillIdxTb do
       for j=lidx,skillIdxTb[i] do
            table.insert(self.pathTb, posTb[j])
            lidx = j
        end
        -- 暂停0.5秒
        for k=1,5 do
            table.insert(self.pathTb, "end"..i)
        end
    end
    self.fastTickCount = 0
    return self.dialogLayer
end

function sioBossSkillTrunSD:getDescParms(scfg)
    if scfg.sType>=100 then
        return {scfg.buffRate*100}
    end
end

function sioBossSkillTrunSD:initSure()
    sioFightVoApi:getFgithVo():pause()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    local function nilFunc()
    end
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("PanelHeaderPopup.png",CCRect(168, 86, 10, 10),nilFunc)
    self.bgLayer:setPosition(G_SW*0.5, G_SH*0.5)
    self.bgSize=CCSizeMake(self.thisW,self.thisH)
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setOpacity(0)
    self.dialogLayer:addChild(self.bgLayer,2)

    local posTb = {ccp(self.thisW*0.5, self.thisH*0.5+100+180), ccp(self.thisW*0.5, self.thisH*0.5+100), ccp(self.thisW*0.5, self.thisH*0.5+100-180)}
    for k,v in pairs(self.skillCfgTb) do
        local scfg=v
        local cardSp=G_addSp(self.bgLayer, posTb[k], "zjdmx_fight_boss_skill_cell_bkg.png", {anchorCcp = ccp(0.5, 0.5)})
        local cw=G_getW(cardSp)
        local ch=G_getH(cardSp)
        local titleLb=G_addWrapLb(cardSp, ccp(5, ch-21), getlocal("zjdmx_skill_name_s"..scfg.sType), G_getLS(20, 16), cw-10, {anchorCcp = ccp(0, 0.5), lbType = "center", fColor=ccc3(37,57,64)})
        local skillIconStr="zjdmx_skill_icon_s"..scfg.sType..".png"
        local skillIcon=G_addSp(cardSp, ccp(90, ch-75), skillIconStr, {anchorCcp = ccp(0.5, 0.5), scale=1})

        for i=1,scfg.limit do
            local starBkg=G_addSp(cardSp, ccp(5+(i-1)*31, 25), "zjdmx_skill_select_starBkg.png", {anchorCcp = ccp(0, 0.5), scale=0.6})
            if i<=scfg.level then
                G_addSp(starBkg, G_getC(starBkg), "zjdmx_skill_select_star.png", {anchorCcp = ccp(0.5, 0.5)})
            end
        end

        local descStr=getlocal("zjdmx_skill_desc_"..(scfg.sType>=100 and "s"..scfg.sType or scfg.sid), sioSelectSkillDialog:getDescParms(scfg))
        G_addLabelView(cardSp, self.layerNum+1, ccp(240, 33), CCSizeMake(350, 80), descStr, {fontsize=G_getLS(18,16), anchorCcp=ccp(0, 0), touchNum=3})
    end

    local function sdFun()
        self:close()
    end
    local sdMenu,sdBtn,lb = G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5, self.thisH*0.5+100-180-120), getlocal("confirm"), "zjdmx_btn_yellow.png", "zjdmx_btn_yellow.png", sdFun, {anchorCcp=ccp(0.5, 1), touchNum=5})
    lb:setColor(ccc3(37,57,64))

    return self.dialogLayer
end

function sioBossSkillTrunSD:tick()
    -- body
end

function sioBossSkillTrunSD:fastTick(dt)
    if #self.pathTb<1 then
        base:removeFromNeedRefresh(self) --停止刷新
        if self.effOverSp then
            self.effOverSp:removeFromParentAndCleanup(true)
            self.effOverSp = nil
        end
        self:initSure(skillCfgTb)
        return
    end
    self.fastTickCount = self.fastTickCount + dt
    if self.fastTickCount<0.1 then
        return
    end
    self.fastTickCount = self.fastTickCount%0.1
    local firstPosTb = table.remove(self.pathTb, 1, 1)
    if firstPosTb=="end1" or firstPosTb=="end2" or firstPosTb=="end3" then
        local idx = tonumber(string.sub(firstPosTb, -1))
        self.selectSpTb[idx]:setVisible(true)
        return
    end
    G_addOneEff(self.titleBkg, ccp(firstPosTb[1], firstPosTb[2]), 5, "zjdmx_skill_boss_select_eff", {isOne=true, anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1})
end

function sioBossSkillTrunSD:playEff()
    
end


