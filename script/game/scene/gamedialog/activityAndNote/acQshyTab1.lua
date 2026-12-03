acQshyTab1=commonDialog:new()

function acQshyTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acQshyTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.clkPos=nil
    self:initTableView()
    return self.bgLayer
end

function acQshyTab1:initTableView()
    local vo=acQshyVoApi:getAcVo()
    G_addSp_noPlist(self.bgLayer, "public/ac_qshy_map.jpg", ccp(0, G_SH-80), {anchorCcp=ccp(0,1)})
    G_addGroup_acTop(self.bgLayer, "qshy_tab1", self.layerNum, 5, vo.st, vo.et, 1)

    self.tvW=G_SW
    self.tvH=G_SH-320
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, self.tvLen)
    self:setTank()
end

function acQshyTab1:tvHandler(cell,idx,cellH)
    local vo=acQshyVoApi:getAcVo()

    local sy=self.tvH-22
    local lbBkg=G_addSp(cell, ccp(0, sy), "ac_qshy_titleBkg.png", {anchorCcp=ccp(0,0.5)})
    G_addLb(lbBkg, ccp(100, G_getH(lbBkg)*0.5), getlocal("ac_qshy_lb1",{vo.curChapter}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})

    local sx=G_getW(lbBkg)+20
    local lbBkg2=G_addSp(cell, ccp(sx, sy), "qshy_p2.png", {anchorCcp=ccp(0,0.5), scale=0.5})
    G_addLb(lbBkg2, ccp(G_getW(lbBkg2), G_getH(lbBkg2)*0.5), vo.jzNum, 22, {anchorCcp=ccp(0,0.5), scale=2})

    sx=sx+G_getW(lbBkg2)+80
    local lbBkg3=G_addSp(cell, ccp(sx, sy), "qshy_p1.png", {anchorCcp=ccp(0,0.5), scale=0.5})
    G_addLb(lbBkg3, ccp(G_getW(lbBkg3), G_getH(lbBkg3)*0.5), vo.djNum, 22, {anchorCcp=ccp(0,0.5), scale=2})

    G_addLb(cell, ccp(20, sy-60), getlocal("ac_qshy_lb10",{acQshyVoApi:getBoxNum()}), G_getLS(22,18), {anchorCcp=ccp(0,0)})

    self:initCell(cell, cellH)
end

function acQshyTab1:initCell(cell, cellH)
    local vo=acQshyVoApi:getAcVo()
    local cardW,cardH,cardM=72, 72, 0
    local hnum,lnum=vo.acCfg.cellNums[2], vo.acCfg.cellNums[1]
    local sx,sy=20-cardW*0.5, cellH-cardW*0.5-100

    G_addScale9Sp(cell, ccp(20-3, sy-cardW*0.5+3), "ac_qshy_kuang.png", CCRect(9, 9, 2, 2), CCSizeMake(cardW*lnum+6, cardH*hnum+6), {anchorCcp=ccp(0,1), opacity=120} )

    local function getPosTb(i,j)
        return ccp(sx+j*(cardW+cardM), sy-(cardH+cardM)*i)
    end
    local addN=12
    local function getPosTb2(i, j, type)
        local posTb=getPosTb(i,j)
        if i<1 or i>hnum or j<1 or j>lnum then
            return
        end
        if vo.m and #vo.m>0 and string.sub(vo.m[j][i], 1, 1)~="0" then
            local sx,sy=posTb.x, posTb.y
            local r=0
            local cw=72*0.5
            local w1=32*0.5
            local h1=25*0.5
            if type=="left" then
                r=-90
                sx=sx+cw-w1+10+addN
            elseif type=="top" then
                r=0
                sy=sy-h1-15-addN
            elseif type=="right" then
                r=90
                sx=sx-cw+w1-10-addN
            elseif type=="bottom" then
                r=180
                sy=sy+h1+15+addN
            end
            return {r, ccp(sx, sy), type, i, j}
        end
    end
    self.arrTb={}
    for i=1,hnum do
        for j=1,lnum do
            self:getCard(cell, getPosTb(i,j), i, j)

            local tb1=getPosTb2(i, j-1, "left")
            local tb2=getPosTb2(i-1, j, "top")
            local tb3=getPosTb2(i, j+1, "right")
            local tb4=getPosTb2(i+1, j, "bottom")
            local tb=tb1 or tb2 or tb3 or tb4
            if vo.m and string.sub(vo.m[j][i], 1, 1)=="0" and tb then
                self:showArrow(cell, tb)
                table.insert(self.arrTb, tb)
            end
        end
    end
end

function acQshyTab1:addMask(sp)
    local sw=G_getW(sp)
    local sh=G_getH(sp)
    -- G_addScale9Sp(sp, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(sw, sh), {anchorCcp=ccp(0,0), opacity=120} )
    G_addSp(sp, ccp(sw*0.5, sh*0.5), "ac_qshy_over.png", {anchorCcp=ccp(0.5,0.5)})
end

-- "0",            // 未知点
-- "1s",            // 起始点
-- "1e",            // 结束点
-- "0b",           // 未领取宝箱点
-- "1b",           // 已领取宝箱点
-- "1c",            // 扫描点
-- "0m1",          // 未消灭npc
-- "1m2",          // 已消灭npc
function acQshyTab1:getCard(bkg, pos, i, j)
    local vo=acQshyVoApi:getAcVo()
    local cardPic="ac_qshy_wenhao.png"
    if vo.m and #vo.m>0 then
        local curStr=vo.m[j][i]
        if curStr=="0" then --未知点
        elseif curStr=="1s" then
            cardPic="ac_qshy_boat.png" --起始点
        elseif curStr=="0e" then
            cardPic="ac_qshy_chu.png" --结束点
        elseif string.sub(curStr, 1, 2)=="0b" or string.sub(curStr, 1, 2)=="1b" then
            cardPic="ac_qshy_box.png" --已领取宝箱点
        elseif curStr=="0c" or curStr=="1c" then
            cardPic="ac_qshy_saomiao.png" --扫描点
        else
            cardPic="ac_qshy_fight.png"
        end

        print(curStr, idx, cardPic)
    end
    local function clkCard()
        if vo.m==nil or #vo.m<1 then
            do return end
        end

        local vo=acQshyVoApi:getAcVo()
        local curStr=vo.m[j][i]
        print(i, j, curStr, "i,j.....")

        self.clkPos={i,j}

        local function doFun(fn, data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                acQshyVoApi:updateData(sData.data.qshy) 
                if sData.data.qshy.reward then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qshy_lb11"),30)
                    FormatItem2(sData.data.qshy.reward, true, true)
                end
                local function callFun()  
                    self:updateUI()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qshy_lb12"),30)
                end

                -- 如果领取的的位置是雷达
                if self.clkPos then
                    local i=self.clkPos[1]
                    local j=self.clkPos[2]
                    if vo.m and vo.m[j][i]=="1c" then
                        self:showFindEff(callFun)
                        do return end
                    end
                end
                self:updateUI()
            end
        end

        local function goFun(fn, data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                acQshyVoApi:updateData(sData.data.qshy) 
                self:updateUI()

                -- -- 如果翻开的的位置是宝箱
                -- if self.clkPos then
                --     local i=self.clkPos[1]
                --     local j=self.clkPos[2]
                --     if vo.m and string.sub(vo.m[j][i], 1, 2)=="0b" then
                --         smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qshy_lb12"),30)
                --     end
                -- end
            end
        end

        local function goFight(fn, data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                acQshyVoApi:updateData(sData.data.qshy) 
                self:updateUI()

                sData.data.report=sData.data.qshy.report
                sData.data.report.w=sData.data.qshy.report.r
                sData.data.report.r=sData.data.qshy.reward or -1

                if sData.data.qshy.reward then
                    FormatItem2(sData.data.qshy.reward, true)
                end
                battleScene:initData(sData)
            end
        end

        local function fightFun(parmTb)
            parmTb.x=j
            parmTb.y=i
            G_dayin(parmTb)
            G_setFormationByIndex(G_FIGHT_TYPE_QSHY,parmTb.fleetinfo,parmTb.hero,parmTb.equip,G_FIGHT_TYPE_QSHY,parmTb.plane,parmTb.sequipSkill,parmTb.at,parmTb.airship)
            socketHelper:qshy_do(parmTb, goFight)
        end

        if string.sub(curStr, 1, 2)=="0m" then
            local isArr=self:canArrive(i, j)
            if isArr==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qshy_lb14"),30)
            else
                GF_showSetTankDialog(self.layerNum+1, G_FIGHT_TYPE_QSHY, {fightFun=fightFun})
            end 
        elseif curStr=="0" then
            local isArr=self:canArrive(i, j)
            if vo.djNum<1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qshy_lb9"),30)
            elseif isArr==true then
                socketHelper:qshy_go(j, i, goFun)
            end
        elseif string.sub(curStr, 1, 2)=="0b" or curStr=="0c" then
            socketHelper:qshy_do({x=j, y=i}, doFun)
        elseif curStr=="0e" then
            self:showRewardDialog()
        end
    end
    G_addSp(bkg, pos, "ac_qshy_cellBkg.png", {anchorCcp=ccp(0.5,0.5)})
    local sp=G_addSp(bkg, pos, cardPic, {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=clkCard, tag=idx})
    
    local curStr=vo.m and vo.m[j][i]
    if curStr and curStr~="1s" and string.sub(curStr, 1, 1)=="1" then
        self:addMask(sp)
    end
end

-- 是否可以到达
function acQshyTab1:canArrive(i,j)
    local isArr=false
    for k,v in pairs(self.arrTb) do
        local x,y=v[4],v[5]
        if x==i and y==j+1 or x==i and y==j-1 or x==i+1 and y==j or x==i-1 and y==j then
            isArr=true
        end
    end
    return isArr
end

function acQshyTab1:showRewardDialog()
    local vo=acQshyVoApi:getAcVo()

    local function sureFun(tag)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.qshy then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qshy_lb13"),30)
                acQshyVoApi:updateData(sData.data.qshy) 
                self:updateUI()
                G_dadian2("ac_qshy_select"..tag)
            end
        end
        socketHelper:qshy_init(tag , realSwitchSubTab)
    end
    local sd=acQshyRewardDialog:new()
    sd:init(self.layerNum+1,CCSizeMake(600, 430),sureFun)
end

function acQshyTab1:showArrow(cell, tb)
    local arrowSp=G_addSp(cell, tb[2], "ac_qshy_arror.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
    arrowSp:setRotation(tb[1])
    local fadeOut=CCFadeOut:create(0.5)
    local fadeIn=CCFadeIn:create(0.5)
    local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
    local repeatForever=CCRepeatForever:create(seq)
    arrowSp:runAction(repeatForever)
end

function acQshyTab1:showFindEff(overFun)
    local function ofun( ... )
        overFun()
    end
    E_dealyFun(self.bgLayer, 2, ofun)

    local ldSp=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH*0.5), "ac_qshy_ld1.png", {anchorCcp=ccp(0.5,0.5), childNum=20, scale=0.5, opacity=0})
    -- 缩放50%-100% 用时0.17秒
    E_scaleTo(ldSp, 1, 0.17)
    -- 透明度动画：0%-100% 用时0.17秒
    E_fadeIn(ldSp, 0.17)
    -- 100%维持 1.49秒   100%-0% 0.34秒
    E_fadeOut(ldSp, 0.34, nil, 0.17+1.49)

    local function callFun()
        local zqSp=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH*0.5), "ac_qshy_ld3.png", {anchorCcp=ccp(0.5,0.5), childNum=20, opacity=0})
        -- 逆时针旋转600度  1.7秒
        E_rotateBy(zqSp, -600, 1.7)
        -- 透明度动画：0%-100% 0.34秒
        E_fadeIn(zqSp, 0.34)
        -- 100%维持 1.02秒   100%-0%   0.34秒
        E_fadeOut(zqSp, 0.34, nil, 0.34+1.02)
    end
    -- 延迟0.17秒出现
    E_dealyFun(ldSp, 0.17, callFun)

    local function callFun2()
        local lightSp1=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH*0.5), "ac_qshy_ld2.png", {anchorCcp=ccp(0.5,0.5), childNum=20, scale=0.78, opacity=0})
        -- 透明度动画：0%-100% 0.5秒   100%-0% 0.7秒
        E_fadeIn(lightSp1, 0.5)
        E_fadeOut(lightSp1, 0.7, nil, 0.5)
    end
    -- 延迟0.17秒出现
    E_dealyFun(ldSp, 0.17, callFun2)

    local function callFun3()
        local lightSp1=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH*0.5), "ac_qshy_ld2.png", {anchorCcp=ccp(0.5,0.5), childNum=20, scale=1.28, opacity=0})
        -- 透明度动画：0%-100% 0.5秒   100%-0% 0.7秒
        E_fadeIn(lightSp1, 0.5)
        E_fadeOut(lightSp1, 0.7, nil, 0.5)
    end
    -- 延迟0.17秒出现
    E_dealyFun(ldSp, 0.4, callFun3)

    local function callFun4()
        local lightSp1=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH*0.5), "ac_qshy_ld2.png", {anchorCcp=ccp(0.5,0.5), childNum=20, scale=2, opacity=0})
        -- 透明度动画：0%-100% 0.5秒   100%-0% 0.7秒
        E_fadeIn(lightSp1, 0.5)
        E_fadeOut(lightSp1, 0.7, nil, 0.5)
    end
    -- 延迟0.17秒出现
    E_dealyFun(ldSp, 0.63, callFun4)
end

function acQshyTab1:updateUI()
    local acVo = acQshyVoApi:getAcVo()
    if acVo ~= nil then
        if self ~= nil and self.tv ~= nil then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acQshyTab1:setTank()
    local isSaved,tank,hero,equipId,planePos,equipSkill,aiTb,airShipId=G_getFormationByIndex(G_FIGHT_TYPE_QSHY,G_FIGHT_TYPE_QSHY)
    tankVoApi:setTankTroopsByType(G_FIGHT_TYPE_QSHY, tank)
    heroVoApi:setHeroTroopsByType(G_FIGHT_TYPE_QSHY, hero)
    AITroopsFleetVoApi:setAITroopsByType(G_FIGHT_TYPE_QSHY,aiTb)
    superEquipVoApi:setBattleEquip(G_FIGHT_TYPE_QSHY,equipId)
    planeVoApi:setBattleEquip(G_FIGHT_TYPE_QSHY,planePos)
    redEquipVoApi:setBattleEquipSkill(G_FIGHT_TYPE_QSHY,equipSkill)
    warAirShipTroopsVoApi:setAirShipId(G_FIGHT_TYPE_QSHY,airShipId)
end

function acQshyTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.clkPos=nil
end
