upgradeRequire2={}
function upgradeRequire2:new()
    local nc={
          }
    setmetatable(nc,self)
    self.__index=self
    nc.isInit=false
    nc.needTb={}
    nc.updateTb={}
    return nc
end

-- 补充满资源需要消耗多少钻石
function upgradeRequire2:getCostNum(isBuild, bType)
    local needTb={}
    local sIx=0
    if isBuild==true then
        needTb=self:getBuildNeedTb()
        if bType and bType==7 then
            sIx=1
        else
            sIx=2
        end
    else
        needTb=self:getTechNeedTb()
        sIx=3
    end
    local costNum=0
    for i=sIx,#needTb do
        local info=needTb[i]
        if info.needRes==true then
            local pid=info.resType
            local needNum=info.needResNum
            costNum=costNum+G_getQuickGem(pid, needNum, info)
        end
    end
    return costNum
end

function upgradeRequire2:getTechNeedTb()
    local maxLevel=technologyVoApi:maxLv(self.techVo.id)
    local addLevel=self.techVo.status==0 and 1 or 2
    if self.techVo.level+addLevel>maxLevel then
        addLevel=1
    end
    local require=technologyVoApi:getUpgradeRequire(self.techVo.id, addLevel)
    local result,results,have,needTb=technologyVoApi:checkUpgradeRequire(self.techVo.id)

    local tb={}
    for k,v in pairs(require) do
        local lvStr=""
        local nameStr,iconPic,needNum
        if k==1 then
            nameStr=getlocal("sample_build_name_08")
            iconPic="Icon_ke_yan_zhong_xin.png"
            needNum=math.max(v, self.techVo.unlockIndex)
            lvStr=G_LV()
        elseif k==2 then
            nameStr=getlocal("honor")
            iconPic="Icon_prestige.png"
            needNum=v
            lvStr=G_LV()
        else
            local resName=v[1]
            nameStr=getlocal(resName)
            iconPic="newUI_resIcon_"..(resName=="money" and "gold" or resName)..".png"
            needNum=v[2]
        end
        tb[k]={}
        tb[k].resType=k>2 and v[1]
        tb[k].needNum=needNum
        tb[k].nameStr=nameStr
        tb[k].iconPic=iconPic
        local hasNum=FormatNumber(have[k])
        tb[k].numStr=getlocal("newUI_speed_lb11", {lvStr..hasNum, lvStr..FormatNumber(needNum)})
        tb[k].needRes=needNum>have[k]
        tb[k].needResNum=needNum-have[k]

        local buffData = G_findBuffData("b5")
        if buffData and tb[k].resType then
            local rTb={metal=1,oil=2,silicon=3,uranium=4,money=5}
            local ixs=rTb[ tb[k].resType ]
            local buffValue=1-buffData.rate[ixs]
            local num=math.ceil(needNum * buffValue)
            tb[k].needNum=num
            tb[k].needRes=num>have[k]
            tb[k].needResNum=num-have[k]
            tb[k].buffStr=getlocal("newUI_speed_lb11", {lvStr..hasNum, lvStr..FormatNumber(num)})
        end
    end
    return tb
end

function upgradeRequire2:getBuildNeedTb()
    if self.bvo and self.bvo.id and G_checkIsSameNumber(self.bvo.id, 127) == true then
        self.bvo = buildingVoApi:getBuildiingVoByBId(self.bvo.id)
    end
    local bvo=self.bvo
    local isShowBuildCenter=false
    if bvo.type==-1 then
        if self.type==7 then
            isShowBuildCenter=true
        end
    else
        if bvo.type==7 then
            isShowBuildCenter=true
        end
    end
    
    -- 这代码没生效过 bvo.id有值   bid是nil
    -- if bvo.bid==116 or bvo.bid==127 then
    --     isShowBuildCenter=true
    -- end

    local tb={}
    local reTb=buildingVoApi:getUpgradeBuildRequire(bvo.id, bvo.type)
    local result,results,have,needTb=buildingVoApi:checkUpgradeRequire(bvo.id, bvo.type)

    -- resType 1主基地登记 2钢铁 3铝框 4钛矿 5深海秘宝r2  (贼坑，需要占位)
    for k,v in pairs(reTb) do
        local nameStr,iconPic,needNum,resType,propKey
        local lvStr=""
        local pic = nil
        if k==1 then
            nameStr=getlocal("commandCenter")
            pic="Icon_zhu_ji_di.png"
            needNum=v
            lvStr=G_LV()
        elseif k==2 then
            nameStr=getlocal("metal")
            pic="newUI_resIcon_metal.png"
            needNum=v
            resType="metal"
        elseif k==3 then
            nameStr=getlocal("oil")
            pic="newUI_resIcon_oil.png"
            needNum=v
            resType="oil"
        elseif k==4 then
            nameStr=getlocal("silicon")
            pic="newUI_resIcon_silicon.png"
            needNum=v
            resType="silicon"
        else
            local bcfg = buildingCfg[bvo.type]
            if bcfg.pid then
                local needItem = FormatItem(bcfg.pid,nil,true)[1]
                nameStr = needItem.name
                pic = needItem.pic
                needNum = needItem.num
                resType = needItem.type
                if bvo.type == 21 then -- 深海秘宝建筑升级道具
                    local cfgNumTb = Split(bcfg.propConsumeArray,",")
                    needNum = cfgNumTb[bvo.level+1] or cfgNumTb[#cfgNumTb]
                    propKey = needItem.key
                end
            end
        end
        local idx=k
        if isShowBuildCenter==true then
            idx=k-1
        end
        tb[idx]={}
        tb[idx].resType=resType
        if propKey then
            tb[idx].propKey = propKey
        end
        tb[idx].needNum=tonumber(needNum)
        tb[idx].nameStr=nameStr
        tb[idx].iconPic=pic
        local hasNum=FormatNumber(have[k])
        tb[idx].numStr=getlocal("newUI_speed_lb11", {lvStr..hasNum, lvStr..FormatNumber(needNum)})
        tb[idx].needRes=tonumber(needNum)>tonumber(have[k])
        tb[idx].needResNum=tonumber(needNum)-tonumber(have[k])
        tb[idx].isShowBuildCenter=isShowBuildCenter

        if bvo.type == 21 and k == 5 then -- 深海秘宝建筑升级道具不参与buff
        else
            if tb[idx].resType then
                local rTb={metal=1,oil=2,silicon=3,uranium=4,money=5}
                local ixs=rTb[ tb[idx].resType ]
                local desVate=1

                local buffData4 = G_findBuffData("b4")
                if buffData4 then
                    desVate=desVate*(1-buffData4.rate[ixs])
                end

                local buffData9 = G_findBuffData("b9")
                if buffData9 and buffData9.building==self.type then
                    desVate=desVate*(1-buffData4.rate[ixs])
                end

                if desVate~=1 then
                    local num=math.ceil(needNum * desVate)
                    tb[idx].needNum=num
                    tb[idx].needRes=num>have[k]
                    tb[idx].needResNum=num-have[k]
                    tb[idx].buffStr=getlocal("newUI_speed_lb11", {lvStr..hasNum, lvStr..FormatNumber(num)})
                end
            end
        end
    end

    return tb
end

function upgradeRequire2:hideCellBkg()
    self.isHideCellBkg=true
end

function upgradeRequire2:initUI(bkg, needTb, goFun2, isBuild)
    self.updateTb={}
    self.bkg=bkg

    local function goFun(a,b,tag)
        goFun2(tag)
    end

    local bkgW=G_getW(bkg)
    local len=#needTb
    local bh=60
    for kk=1,len do
        local v=needTb[kk]
        local sy=G_getH(bkg)-kk*bh
        local bkgStr=isBuild and "newUI_bkg6.png" or "newUI_bkg6.png"
        local opacity=isBuild and kk%2~=0 and 255 or 0
        local cellBkg=G_addScale9Sp(bkg, ccp(0,sy+2), bkgStr, CCRect(25,25,1,1), CCSizeMake(bkgW,bh-2), {anchorCcp=ccp(0,0), chilNum=1, opacity=opacity} )
        local cy=G_getH(cellBkg)*0.5
        local iocn=G_addSp(cellBkg, ccp(36,cy), v.iconPic, {scale=0.76, anchorCcp=ccp(0,0.5), scale=0.5})
        if v.iconPic == "Icon_zhu_ji_di.png" then
            iocn:setScale(0.15)
        elseif v.iconPic == "Icon_ke_yan_zhong_xin.png" then
            iocn:setScale(0.25)
        end
        local nameLb=G_addLb(cellBkg, ccp(120,cy), v.nameStr, G_getLS(22,16), {anchorCcp=ccp(0,0.5), fColor=(v.needRes and G_ColorRed or G_ColorEquipGreen)})
        local rLb=G_addLb(cellBkg, ccp(360,cy), v.numStr, G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor=(v.needRes and G_ColorRed or G_ColorEquipGreen)})
        local okSp=G_addSp(cellBkg, ccp(bkgW-120,cy), v.needRes and "newUI_deldel.png" or "newUI_gou.png" , {anchorCcp=ccp(0.5,0.5)})
        local goSpBkg=G_addScale9Sp(cellBkg, ccp(bkgW,cy), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(180, bh-2), {layerNum=self.layerNum, anchorCcp=ccp(1,0.5), touchNum=2, opacity=0, callFun=goFun, tag=kk})
        local goSp=G_addSp(cellBkg, ccp(bkgW-50,cy), (kk<=1 and v.isShowBuildCenter==false) and "newUI_goto.png" or "newUI_plusBtn.png" , {anchorCcp=ccp(0,0.5), tag=kk, layerNum=self.layerNum, touchNum=2, callFun=goFun})
        if v.needRes==false then
            goSp:setPositionY(9999)
            goSpBkg:setPositionY(9999)
        end
        self.updateTb[kk]={cy, nameLb, rLb, okSp, goSp, nil, nil, goSpBkg}
        if self.isHideCellBkg then
            cellBkg:setOpacity(0)
        end
    end
end

function upgradeRequire2:create_build(bkg, bvo, layerNum, callFun)
    self.layerNum = layerNum
    self.bvo=bvo
    self.gotoTab1=gotoTab1
    
    if buildingVoApi:isMax(bvo)==true then
        G_addLb(bkg, ccp(G_getW(bkg)*0.5, G_getH(bkg)*0.5), getlocal("newUI_speed_lb25"), 22, {anchorCcp=ccp(0.5,0.5), fColor=G_ColorEquipGreen})
    else
        local needTb=self:getBuildNeedTb()
        local function gotoFun(tag)
            if tag==1 and bvo.id~=1 then
                G_goToDialog("centerBuild", self.layerNum)
            else
                if tag == 5 then
                    relicVoApi:showGameDialog(3)
                    G_closeAllCommonDialog()
                else
                    local needTb=self:getBuildNeedTb()
                    G_showBuyResDialog(self.layerNum, needTb[tag].resType, needTb[tag].needNum, callFun)
                end
            end
        end
        self:initUI(bkg, needTb, gotoFun, true)
    end
    self.isInit=true
end

-- showType:build,skill等 id:ID type:type
function upgradeRequire2:create_tech(bkg, techVo, layerNum, gotoTab1, closeFun)
    self.layerNum = layerNum
    self.techVo=techVo
    self.gotoTab1=gotoTab1
    self.closeFun=closeFun

    local techLv=techVo.level
    local maxTechLv=playerVoApi:getMaxLvByKey("techMaxLevel")
    local maxTechLv2=tonumber(techCfg[techVo.id].maxLevel)
    local isMax=techLv>=maxTechLv or techLv>=maxTechLv2
    local isMax2=techVo.status~=0 and (techLv+1>=maxTechLv or techLv+1>=maxTechLv2)
    -- if isMax==true or isMax2==true then
    --     G_addLb(bkg, ccp(G_getW(bkg)*0.5, G_getH(bkg)*0.5), getlocal("newUI_speed_lb10"), 22, {anchorCcp=ccp(0.5,0.5), fColor=G_ColorEquipGreen})
    -- else
        local needTb=self:getTechNeedTb()
        local function gotoFun(tag)
            if tag==1 then
                if self.gotoTab1 then
                    self.gotoTab1()
                end
                if self.closeFun then
                    self.closeFun()
                end
            elseif tag==2 then
                G_goToDialog("huizhang",self.layerNum,true)
                if self.closeFun then
                    self.closeFun()
                end
            else
                local needTb=self:getTechNeedTb()
                G_showBuyResDialog(self.layerNum, needTb[tag].resType, needTb[tag].needNum)
            end
        end
        self:initUI(bkg, needTb, gotoFun)
    -- end
    self.isInit=true
end

function upgradeRequire2:setTechVo(techVo)
    self.techVo=techVo
    self:tick_tech()
end

function upgradeRequire2:setBuildVo(bvo)
    self.bvo=bvo
    self:tick_build()
end

function upgradeRequire2:tick_tech()
    local needTb=self:getTechNeedTb()
    return self:tick(needTb)
end

function upgradeRequire2:tick_build()
    local needTb=self:getBuildNeedTb()
    return self:tick(needTb)
end

function upgradeRequire2:tick(needTb)
    if self.isInit==false then
        do return end
    end
    local isAllOk=true
    for k,v in pairs(self.updateTb) do
        local cy, nameLb, rLb, okSp, goSp, goSpBkg=v[1],v[2],v[3],v[4],v[5],v[8]
        local info=needTb[k]

        rLb:setString(info.numStr)

        if self.needTb[k]==nil or self.needTb[k]~=info.needRes then
            self.needTb[k]=info.needRes
            if info.needRes==true and goSp and goSp:getPositionY()~=cy then
                nameLb:setColor(G_ColorRed)
                rLb:setColor(G_ColorRed)
                okSp:initWithSpriteFrameName("newUI_deldel.png")
                goSp:setPositionY(cy)
                goSpBkg:setPositionY(cy)
            elseif info.needRes==false and goSp and goSp:getPositionY()~=9999 then
                nameLb:setColor(G_ColorEquipGreen)
                rLb:setColor(G_ColorEquipGreen)
                okSp:initWithSpriteFrameName("newUI_gou.png")
                goSp:setPositionY(9999)
                goSpBkg:setPositionY(9999)
            end
        end

        if info.needRes==true then
            isAllOk=false
        end

        if info.buffStr then
            local parentSp=rLb:getParent()
            rLb:setPositionY(cy+12)
            if self.updateTb[k][7]==nil then
                self.updateTb[k][6]=G_addSp(parentSp, ccp(G_getPx(rLb), cy+12), "redline.jpg", {anchorCcp=ccp(0.5,0.5), scaleX=G_getW(rLb)/4, childNum=3})
                self.updateTb[k][7]=G_addLb(parentSp, ccp(G_getPx(rLb), cy-12), info.buffStr, G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
            else
                self.updateTb[k][7]:setString(info.buffStr)
            end
            self.updateTb[k][7]:setColor(info.needRes and G_ColorRed or G_ColorEquipGreen)
        else
            rLb:setPositionY(cy)
            if self.updateTb[k][6] then
                self.updateTb[k][6]:removeFromParentAndCleanup(true)
                self.updateTb[k][6]=nil
            end
            if self.updateTb[k][7] then
                self.updateTb[k][7]:removeFromParentAndCleanup(true)
                self.updateTb[k][7]=nil
            end
        end
    end
    return isAllOk
end

function upgradeRequire2:dispose()
    self.layerNum = nil
    self.techVo=nil
    self.gotoTab1=nil
    self.closeFun=nil
    self.needTb={}
    self.updateTb={}
    self.isInit=false
end

