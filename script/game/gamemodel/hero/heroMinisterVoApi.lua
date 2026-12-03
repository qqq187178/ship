heroMinisterVoApi = {
    allMinisterVoTb={}, --所有的内政官
    skillTb={},
    buildingTb={},
    bagTb={},
    lottery={},
}

function heroMinisterVoApi:getInitData(callBack)
    local function getDataback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self.ministerTb=sData.data.minister.minister
            self.skillTb=sData.data.minister.skill
            self.buildingTb=sData.data.minister.building
            self.bagTb=sData.data.minister.bag
            self:initAllMinisterVo(self.ministerTb, self.skillTb)
            self.lottery=sData.data.minister.lottery
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:minister_refresh(getDataback)
end

function heroMinisterVoApi:initAllMinisterVo(ministerTb, skillTb)
    self.allMinisterVoTb={}
    for k,v in pairs(ministerCfg.ministerList) do
        local vo=heroMinisterVo:new()
        vo:initVo(k, ministerTb[k] or {}, skillTb)
        table.insert(self.allMinisterVoTb, vo)

        local function sortfunction(a,b)
            return a.sortIdx>b.sortIdx
        end
        table.sort(self.allMinisterVoTb, sortfunction)
    end
end

function heroMinisterVoApi:updateData(sData)
    local mData=sData.data.minister
    if mData then
        if mData.minister then
            self.ministerTb=mData.minister
        end
        if mData.skill then
            self.skillTb=mData.skill
        end
        if mData.building then
            self.buildingTb=mData.building
        end
        if mData.bag then
            self.bagTb=mData.bag
        end
        if mData.lottery then
            self.lottery=mData.lottery
        end
        self:initAllMinisterVo(self.ministerTb, self.skillTb)
    end
end

function heroMinisterVoApi:getMinisterTb()
    return self.ministerTb
end

function heroMinisterVoApi:getLottery()
    return self.lottery
end

function heroMinisterVoApi:getSkillTb()
    return self.skillTb
end

-- 根据mid获取内政官vo
function heroMinisterVoApi:getMinisterVoByMid(mid)
    for k,v in pairs(self.allMinisterVoTb) do
        if v.mid==mid then
            return v
        end
    end
    return nil
end

--a=内政官某种属性值=属性基础值（ministerList中initAttrValue字段）*（品质对应等级属性系数（ministerLevelList中attrParam字段）+品质对应星级属性系数（ministerStarList中attrParam字段））
--e=内政官属性强度=属性强度基数（ministerList中initQd字段）*（品质对应等级属性系数（ministerLevelList中attrParam字段）+品质对应星级属性系数（ministerStarList中attrParam字段））
--f=内政官天赋强度=天赋强度基数（buffEffectList中initQd字段）*内政官品质对应等级天赋系数（ministerLevelList中buffParam字段）
--g=内政官总强度=e+f
--h=未装备时技能强度=技能基础强度（buffEffectList中initQd字段）*技能等级对应强度系数（skiilLevelList中qdParam字段）
--i=装备后技能强度=h*a÷skillBaseAttr

-- 获取强度 1内政官 2天赋 3装备后技能强度 4未装备时技能强度
function heroMinisterVoApi:getQD(vo, type)
    if type==4 then
        local skillId=vo
        local skillMid=heroMinisterVoApi:getSkillTb()[skillId]
        local mVo=nil
        if skillMid and skillMid[2] and skillMid[2]~="0" then
            mVo=heroMinisterVoApi:getMinisterVoByMid(skillMid[2])
        end
        if mVo then
            return self:getQD(mVo, 3)
        else
            local sCfg=ministerCfg.buffEffectList[skillId]
            local baseNum=sCfg.initQd
            local skillLv=skillMid and skillMid[1] or 1
            local sLVNum=ministerCfg.skillLevelList[skillLv].qdParam
            local num=baseNum*sLVNum
            return num
        end
    end

    local qdNum=0
    local mCfg=ministerCfg.ministerList[vo.mid]
    local mLvCfg=ministerCfg.ministerLevelList[vo.lv]
    local mStarCfg=ministerCfg.ministerStarList[vo.starNum] or {}

    local sCfg=ministerCfg.buffEffectList
    local sLVCfg=ministerCfg.skillLevelList

    local lvNum=mLvCfg["attrParam"..vo.quality]
    local starNum=mStarCfg["attrParam"..vo.quality] or 0

    local function getE()
        local baseNum=mCfg.initQd
        local num=baseNum*(lvNum + starNum)
        return num
    end

    local function getF(idx)
        local baseNum=vo.tfIdTb[idx] and sCfg[vo.tfIdTb[idx]].initQd or 0
        local num=baseNum*lvNum
        return num
    end

    local function getH()
        if vo.skillId==nil then
            return 0
        end
        local sCfg=sCfg[vo.skillId]
        local baseNum=sCfg.initQd
        local sLVNum=sLVCfg[vo.skillLv].qdParam
        local num=baseNum*sLVNum
        return num
    end

    local function getA()
        if vo. skillId then
            local baseNum=mCfg["initAttrValue"..sCfg[vo.skillId].attrType]
            local num=baseNum*(lvNum+starNum)
            return num
        else
            return 0
        end
    end

    local function getI()
        local num=getH()*getA()/ministerCfg.skillBaseAttr
        return num
    end

    local qdNum=0
    if type==nil then
        qdNum=getE()+getF(1)+getF(2)+getI()
    elseif type==1 then
        qdNum=getF(1)
    elseif type==2 then
        qdNum=getF(2)
    elseif type==3 then
        qdNum=getI()
    end
    qdNum=math.ceil(qdNum)
    return qdNum
end

function heroMinisterVoApi:isTj(bid, mid)
    if bid==nil or mid==nil then
        return false
    end
    local recommendMid=ministerCfg.buildingList[bid].recommendMid
    local isShow=false
    for k2,v2 in pairs(recommendMid) do
        if v2==mid then
            isShow=true
        end
    end
    return isShow
end

-- 获取当前拥有的内政官
-- 推荐（可选）＞可选＞已委任＞品质 
function heroMinisterVoApi:getHasMinisterVo(bid)
    local voTb={}
    for k,v in pairs(self.allMinisterVoTb) do
        if v.isHave==true then
            if self:isTj(bid, v.mid)==true then
                v.sortIdx2=v.sortIdx2*1000
            elseif v.bid==nil then
                v.sortIdx2=v.sortIdx2*100
            end
            table.insert(voTb, v)
        end
    end

    local function sortFun(a,b)
        if a.sortIdx2 and b.sortIdx2 then
            return a.sortIdx2>b.sortIdx2
        end
    end
    table.sort(voTb, sortFun)
    
    return voTb
end

-- 获取所有的内政官，quality筛选特定类型的 0全部
function heroMinisterVoApi:getAllMinisterVo(quality)
    if quality==nil or quality==0 then
        return self.allMinisterVoTb
    end

    local voTb={}
    for k,v in pairs(self.allMinisterVoTb) do
        if v.quality==quality then
            table.insert(voTb, v)
        end
    end
    return voTb
end

function heroMinisterVoApi:isOpen()
    local isLv=playerVoApi:getPlayerLevel()>=ministerCfg.openLv
    local isOpen=base.minister==1
    return isLv and isOpen
end

function heroMinisterVoApi:getBuildCfgByType(type)
    local cfg=ministerCfg.buildingList
    local cfgTb={}
    for k,v in pairs(cfg) do
        if v.groups==type then
            v.bid=k
            table.insert(cfgTb, v)
        end
    end
    return cfgTb
end

function heroMinisterVoApi:getBuildName(buffId)
    local cfg=ministerCfg.buffEffectList[buffId]
    if cfg.buildingIndex then
        local buildCfg=ministerCfg.buildingList[cfg.buildingIndex]
        return getlocal(buildCfg.name)
    else
        return ""
    end
end

function heroMinisterVoApi:getBuffInfo(buffId, vo)
    local info={}
    local cfg=ministerCfg.buffEffectList[buffId]
    local buffType=hxbuffCfg.buffList[cfg.buffId].paraType
    info.name=getlocal(cfg.name)
    info.buffId=buffId
    info.descStr=cfg.desc
    info.buildingIndex=cfg.buildingIndex
    
    -- 获取天赋的信息
    if cfg.group==1 then
        local desc,nextLvDesc,descParam=self:getTFInfo(buffId, vo)

        info.desc=desc
        info.nextLvDesc=nextLvDesc
        info.descParam=descParam
    elseif cfg.group==2 then
        info.bName=self:getBuildName(buffId)

        --建筑上属性效果=建筑对应buff效果属性系数（buffEffectList中attrParam字段）*委任在该建筑上的内政官对应类型属性之和
        local num=cfg.attrParam*vo.sxTb[cfg.attrType]
        num=self:getSkillNum(buffType, num)

        info.desc=getlocal(cfg.desc,{num})
        info.descParam=num

    elseif cfg.group==3 then
        info.name=getlocal(cfg.name)
        local skillInfo=self:getSkillInfo(buffId, vo)
        info.desc=skillInfo.desc
        info.desc2=skillInfo.desc2
        info.nextLvDesc=skillInfo.nextLvDesc
        info.skillLv=skillInfo.skillLv
        info.isUse=skillInfo.isUse
        info.isHas=skillInfo.isHas
        info.descParam=skillInfo.num
        info.desc3=skillInfo.desc3

        info.vo=vo
        info.fid=cfg.fid
        info.hasNum_sp=heroMinisterVoApi:getBagNum(cfg.fid)
        info.hasNum_exp=heroMinisterVoApi:getBagNum("p2")
        info.maxNum_hc=ministerCfg.sFragmentList[cfg.fid].needNums
        if info.skillLv<ministerCfg.skillMaxLv then
            info.maxNum_sp_lv=ministerCfg.skillLevelList[info.skillLv+1].needFNums
            info.maxNum_exp_lv=ministerCfg.skillLevelList[info.skillLv+1].needExp
        end
    end

    return info
end

--内政官天赋效果值=天赋基础值（buffEffectList中initValue字段）*内政官品质对应等级天赋系数（ministerLevelList中buffParam字段）
function heroMinisterVoApi:getTFInfo(skillId, vo)
    local desc=""
    local nextLvDesc=""
    local cfg=ministerCfg.buffEffectList[skillId]
    local paraType=hxbuffCfg.buffList[cfg.buffId].paraType

    local num=cfg.initValue*(ministerCfg.ministerLevelList[vo.lv]["buffParam"..vo.quality] or 1)
    num=self:getSkillNum(paraType, num)
    desc=getlocal(cfg.desc,{num})

    if vo.lv<vo.maxLv then
        local num2=cfg.initValue*(ministerCfg.ministerLevelList[vo.lv+1]["buffParam"..vo.quality] or 1)
        
        num2=self:getSkillNum(paraType, num2)
        nextLvDesc=getlocal(cfg.desc,{num2})
    end

    return desc, nextLvDesc, num
end

function heroMinisterVoApi:getSkillNum(buffType, num)
    if buffType==3 then
        return math.floor(num)
    else
        return num*100
    end
end

-- 获取技能信息
function heroMinisterVoApi:getSkillInfo(skillId, vo)
    local cfg=ministerCfg.buffEffectList[skillId]
    local buffType=hxbuffCfg.buffList[cfg.buffId].paraType
    local info={}
    info.isHas=self.skillTb[skillId]~=nil
    info.skillLv=1
    if info.isHas then
        info.skillLv=self.skillTb[skillId][1]
    end
    local skillLv=info.skillLv
    local ministerNum=vo and vo.sxTb[cfg.attrType] or 1
    --技能被装备后生效，效果值=技能等级对应属性系数（buffEffect中lvAttrParam字段）*该内政官对应属性值÷skillBaseAttr
    local skillEffNum=cfg.lvAttrParam[skillLv]*ministerNum/ministerCfg.skillBaseAttr
    skillEffNum=self:getSkillNum(buffType, skillEffNum)
    info.desc=getlocal(cfg.desc, {skillEffNum})
    info.num=skillEffNum
    info.desc3=getlocal(cfg.desc.."_2")

    if skillLv<ministerCfg.skillMaxLv then
        local skillEffNum2=cfg.lvAttrParam[skillLv+1]*ministerNum/ministerCfg.skillBaseAttr
        skillEffNum2=self:getSkillNum(buffType, skillEffNum2)
        info.nextLvDesc=getlocal(cfg.desc, {skillEffNum2})
    end

    local p1=ministerCfg.skillBaseAttr
    local p2=getlocal("heroMiniSter_property_"..cfg.attrType)
    local p3=self:getSkillNum(buffType, cfg.lvAttrParam[skillLv])
    if buffType==3 then
        desc2=getlocal("heroMiniSter_lb20",{p1, p2, p3})
    else
        desc2=getlocal("heroMiniSter_lb43",{p1, p2, p3})
    end
    info.desc2=desc2

    info.isUse=self.skillTb[skillId] and self.skillTb[skillId][2]~="0"

    return info
end

-- 获取背包里的数量
function heroMinisterVoApi:getBagNum(id)
    for k,v in pairs(self.bagTb) do
        if k==id then
            return v
        end
    end
    return 0
end

function heroMinisterVoApi:setBagNum(key, num)
    -- local subKey=string.sub(key,1,1)
    -- print("xxxxldsjflsd", key, num)
    -- G_dayin(self.bagTb)
    -- if subKey=="p" then
    --     for k,v in pairs(self.bagTb) do
    --         print(k,v)
    --     end
    -- -- elseif subKey=="f" then
    -- end
end

-- 获取背包
function heroMinisterVoApi:getBag(type)
    local cfg=nil
    local cfg2=nil
    local findStr="p"
    if type==1 then
        findStr="mf"
        cfg=ministerCfg.mFragmentList
        cfg2=ministerCfg.ministerList
    elseif type==2 then
        findStr="sf"
        cfg=ministerCfg.sFragmentList
        cfg2=ministerCfg.buffEffectList
    else
        cfg=ministerCfg.propList
    end

    local rdTb={}
    for k,v in pairs(self.bagTb) do
        local str=string.sub(k, 1, 2)
        local str2=string.sub(k, 1, 1)
        if str==findStr or findStr==str2 then
            local rd={}
            rd.minister={}
            rd.minister[k]=v
            local rd2=FormatItem(rd, true, true)[1]
            if cfg2==nil then
                rd2.index=cfg[rd2.key].index
            elseif cfg then
                rd2.index=cfg2[cfg[rd2.key].eid or cfg[rd2.key].mid].index
            end
            table.insert(rdTb, rd2)
        end
    end

    local function sortFun(a,b)
        if a.index and b.index then
            return a.index>b.index
        end
    end
    table.sort(rdTb, sortFun)

    return rdTb
end

-- 获取某个技能遗忘返还的资源和经验数量
function heroMinisterVoApi:getSkillReturn(skillId, skillLv)
    local cfg=ministerCfg.buffEffectList[skillId]
    local totalSp=0
    local totalExp=0
    for i=2,skillLv do
        local costSp=ministerCfg.skillLevelList[i].needFNums
        local costExp=ministerCfg.skillLevelList[i].needExp
        totalSp=totalSp+costSp
        totalExp=totalExp+costExp
    end
    local returnSp=math.ceil(totalSp*ministerCfg.sfReturnRate)
    local returnExp=math.ceil(totalExp*ministerCfg.sExpReturnRate)
    return returnSp, returnExp
end

-- 获取所有技能
function heroMinisterVoApi:getHasSkill(type)
    local skillTb={}
    local skillCfg=ministerCfg.buffEffectList
    -- 当前＞未被选择＞已选＞未合成。
    for k,v in pairs(skillCfg) do
        if v.group==3 then
            local cfg=G_clone(v)
            -- 是否拥有的技能
            for k2,v2 in pairs(self.skillTb) do
                if k==k2 then
                    -- 是否装备了
                    if v2[2]~="0" then
                        cfg.sortIdx=10000+cfg.index
                    else
                        cfg.sortIdx=1000+cfg.index
                    end
                end
            end

            local hasNum=self:getBagNum(cfg.fid)
            local neednum=ministerCfg.sFragmentList[cfg.fid].needNums
            if cfg.sortIdx==nil and hasNum>0 then
                cfg.sortIdx=100+cfg.index
                if hasNum>neednum then
                    cfg.sortIdx=cfg.sortIdx*100
                end
            end

            if cfg.sortIdx==nil then
                cfg.sortIdx=cfg.index
            end

            if type==0 then
                table.insert(skillTb, cfg)
            elseif type==cfg.attrType then
                table.insert(skillTb, cfg)
            end
        end
    end
    local function sortFun(a,b)
        return a.sortIdx>b.sortIdx
    end
    table.sort(skillTb, sortFun)
    return skillTb
end

-- 获取所有已经有的技能，包括只有碎片的技能
-- function heroMinisterVoApi:getHasSkill(type)
--     local skillTb={}
--     local skillCfg=ministerCfg.buffEffectList
--     -- 当前＞未被选择＞已选＞未合成。
--     for k,v in pairs(skillCfg) do
--         if v.group==3 then
--             local cfg=G_clone(v)
--             -- 是否拥有的技能
--             for k2,v2 in pairs(self.skillTb) do
--                 if k==k2 then
--                     -- 是否装备了
--                     if v2[2]~="0" then
--                         cfg.sortIdx=10000+cfg.index
--                     else
--                         cfg.sortIdx=1000+cfg.index
--                     end
--                 end
--             end

--             if cfg.sortIdx==nil and self:getBagNum(cfg.fid)>0 then
--                 cfg.sortIdx=100+cfg.index
--             end

--             if cfg.sortIdx then
--                 if type==0 then
--                     table.insert(skillTb, cfg)
--                 elseif type==cfg.attrType then
--                     table.insert(skillTb, cfg)
--                 end
--             end
--         end
--     end
--     local function sortFun(a,b)
--         return a.sortIdx>b.sortIdx
--     end
--     table.sort(skillTb, sortFun)
--     return skillTb
-- end

function heroMinisterVoApi:getBuildDesc(type, vo)
    local descTb={}
    local buildCfgTb=ministerCfg.buildingList
    for k,v in pairs(buildCfgTb) do
        if v.attrType==type then
            local buffInfo=self:getBuffInfo(v.eid, vo)

            table.insert(descTb, {buffInfo.bName, buffInfo.desc})
        end
    end
    return descTb
end

-- 获取建筑自己的技能
function heroMinisterVoApi:getBuildDesc2(bid, ovTb)
    local bcfg=ministerCfg.buildingList[bid]
    local sxNum,sxNumTb=self:getBuildMinisterSX(bid, ovTb)
    local scfg=ministerCfg.buffEffectList[bcfg.eid]

    local num=scfg.attrParam*sxNumTb[bcfg.attrType]
    local buffType=hxbuffCfg.buffList[scfg.buffId].paraType
    num=self:getSkillNum(buffType, num)
    return scfg.desc, scfg.buffId, num
end

function heroMinisterVoApi:addSX(cell, pos, bid, lbW)
    local cfg=ministerCfg.buildingList[bid]
    local name=getlocal("heroMiniSter_property_"..cfg.attrType)
    local sxNum,sxNumTb=self:getBuildMinisterSX(bid)
    G_addWrapLb(cell, pos, getlocal("heroMiniSter_lb62", {name, sxNumTb[cfg.attrType]}), G_getLS(20,16), lbW, {anchorCcp=ccp(0,1), lbType="left"})
end

-- 获取建筑上的内政官属性
function heroMinisterVoApi:getBuildMinisterSX(bid, ovTb)
    local voTb=ovTb or self:getBuildMinister(bid)
    local sxTb={0,0,0}
    local totalNum=0
    for k,v in pairs(voTb) do
        for k2,v2 in pairs(v.sxTb) do
            sxTb[k2]=sxTb[k2]+v2
            totalNum=totalNum+v2
        end
    end
    return totalNum, sxTb
end

-- 获取建筑上的内政官
function heroMinisterVoApi:getBuildMinister(bid)
    local voTb={}
    local midTb=self.buildingTb[bid] or {}
    for k,v in pairs(midTb) do
        local vo=self:getMinisterVoByMid(v)
        voTb[k]=vo
    end
    return voTb
end

-- 是否达到建筑解锁等级
function heroMinisterVoApi:isLock(bid, idx)
    local cfg=ministerCfg.buildingList[bid]
    local isLock=true
    local needLv=cfg.needBuildingLv[idx]
    if needLv==0 then
        local isOpen=buildingVoApi:isLockBuild(cfg.buildingType[1])
        isLock=not isOpen
    else
        local maxLv=0
        for k,v in pairs(cfg.buildingType) do
            local bvoTb=buildingVoApi:getBuildingVoHaveByBtype(v)
            for k2,v2 in pairs(bvoTb) do
                maxLv=math.max(v2.level, maxLv)
            end
        end
        isLock=maxLv<needLv
    end
    return isLock
end

function heroMinisterVoApi:getBuildEffStr2(bid)
    local info=self:getBuildEffStr(bid)
    if bid then
        local desc,buffId,num=self:getBuildDesc2(bid)
        table.insert(info, 1, {desc=getlocal(desc, {num})})
    end
    return info
end

-- 获取多个内政官效果合集
function heroMinisterVoApi:getBuildEffStr(bid)
    local info={}
    local voTb=self:getBuildMinister(bid)
    for k,vo in pairs(voTb) do
        if vo.tfIdTb[1] then
            local ftInfo=self:getBuffInfo(vo.tfIdTb[1], vo)
            ftInfo.str=getlocal("heroMiniSter_lb18")
            if bid==ftInfo.buildingIndex then 
                table.insert(info, ftInfo)
            end
        end
        if vo.tfIdTb[2] then
            local ftInfo=self:getBuffInfo(vo.tfIdTb[2], vo)
            ftInfo.str=getlocal("heroMiniSter_lb18")
            if bid==ftInfo.buildingIndex then 
                table.insert(info, ftInfo)
            end
        end
        if vo.skillId then
            local skillInfo=self:getBuffInfo(vo.skillId, vo)
            skillInfo.str=getlocal("heroMiniSter_lb19")
            table.insert(info, skillInfo)
        end
    end

    local info2={}
    for k,v in pairs(info) do
        if info2[v.buffId]==nil then
            info2[v.buffId]=v
        else
            info2[v.buffId].descParam=info2[v.buffId].descParam+v.descParam
        end
        info2[v.buffId].desc=getlocal(info2[v.buffId].descStr, {info2[v.buffId].descParam})
    end

    local info3={}
    for k,v in pairs(info2) do
        table.insert(info3, v)
    end

    
    return info3
end

function heroMinisterVoApi:getCard(bkg, posTb, vo, layerNum, clkCardFun, tag, isShowBid, iconOnly)
    if vo==nil then
        return nil
    end
    local cardSp=G_addSp(bkg, posTb, "minister_bkg"..vo.quality..".png", {layerNum=layerNum, touchNum=2, callFun=clkCardFun, anchorCcp=ccp(0,1), tag=tag})
    local cardW=G_getW(cardSp)
    local cardH=G_getH(cardSp)
    local selectSp=G_addSp(cardSp, ccp(cardW*0.5, cardH*0.5), "minister_selectBkg.png", {anchorCcp=ccp(0.5,0.5)})
    selectSp:setVisible(false)

    local headSp=G_addSp(cardSp, ccp(cardW*0.5, cardH), vo.headPic, {anchorCcp=ccp(0.5,1)})
    G_addSp(cardSp, ccp(3, cardH-3), "minister_t"..vo.type..".png", {anchorCcp=ccp(0,1)})

    local nameLb=G_addWrapLb(cardSp, ccp(2, 19), getlocal(vo.name), G_getLS(18,16), cardW-4, {anchorCcp=ccp(0,0.5), lbType="center"})
    local lvLb=G_addLb(cardSp, ccp(5, 66), G_LV()..vo.lv, 20, {anchorCcp=ccp(0,0)})

    -- star
    for i=1,vo.maxStar do
        local sx=15+(i-1)*20
        local scale=0.5
        if i<=vo.starNum then
            G_addSp(cardSp, ccp(sx,50), "StarIcon.png", {anchorCcp=ccp(0.5,0.5), scale=scale})
        else
            G_addSp(cardSp, ccp(sx,50), "starIconEmpty.png", {anchorCcp=ccp(0.5,0.5), scale=scale, opacity=255*0.6})
        end
    end
    
    
    local tjSp=nil
    if vo.isHave==false then
        G_addScale9Sp(cardSp, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(cardW, cardH), {anchorCcp=ccp(0,0)} )
        if iconOnly then
            return cardSp
        end
        -- G_addWrapLb(cardSp, ccp(2, cardH*0.5), getlocal("heroMiniSter_lb44"), G_getLS(22,18), cardW-4, {anchorCcp=ccp(0,0.5), lbType="center", fColor=G_ColorRed})
        local curNum=heroMinisterVoApi:getBagNum(vo.fid)
        local maxNum=ministerCfg.mFragmentList[vo.fid].needNums
        if curNum>=maxNum then
            G_addSp(cardSp, ccp(cardW,cardH), "IconTip.png", {anchorCcp=ccp(1,1), scale=0.8})
        end
    else
        if iconOnly then
            return cardSp
        end
        if vo.bid and isShowBid==true then
            G_addSp(cardSp, ccp(cardW+6, cardH+6), "minister_gou.png", {anchorCcp=ccp(1,1)})
        end

        if vo.skillId==nil then
            G_addSp(cardSp, ccp(cardW-5, 52), "minister_plus.png", {anchorCcp=ccp(1,0.5)})
        end

        if self:canLevelStar2(vo)==true or self:canLevelUp2(vo)==true then
            G_addSp(cardSp, ccp(cardW-5, 68), "minister_arrow.png", {anchorCcp=ccp(1,0)})
        end

        tjSp=G_addSp(cardSp, ccp(G_getW(cardSp)+6, 62), "minister_tj.png", {anchorCcp=ccp(1,0)})
        tjSp:setVisible(false)
    end

    return cardSp, selectSp, tjSp
end

-- 能否升级，检查升级材料是否够
function heroMinisterVoApi:canLevelUp2(vo)
    local canUp=self:canLevelUp(vo)
    if canUp==true then
        local curNum=heroMinisterVoApi:getBagNum("p1")
        local maxNum=ministerCfg.ministerLevelList[vo.lv+1].needExp
        if curNum>=maxNum then
            return true
        end
    end
    return false
end

-- 能否升星，检查升级材料是否够
function heroMinisterVoApi:canLevelStar2(vo)
    local canStar=self:canLevelStar(vo)
    if canStar==true then
        local curNum=heroMinisterVoApi:getBagNum(vo.fid)
        local maxNum=ministerCfg.ministerStarList[vo.starNum+1].needFNums
        if curNum>=maxNum then
            return true
        end
    end
    return false
end

-- 能否升级
function heroMinisterVoApi:canLevelUp(vo)
    local canUp=vo.lv<vo.maxLv
    
    -- 能升星就不能升级
    local canStar=self:canLevelStar(vo)
    return canUp and canStar==false
end

-- 能否升星
function heroMinisterVoApi:canLevelStar(vo)
    local canStar=false
    local cfg=ministerCfg.ministerStarList
    for k,v in pairs(cfg) do
        if (vo.starNum+1)==v.star and vo.lv==v.lvLimit then
            canStar=true
        end
    end

    -- 不要在这里检查碎片，会影响heroMinisterVoApi:canLevelUp
    return canStar
end

function heroMinisterVoApi:getTroopNumAdd()
    if base.ministerBuff then
        for k, v in pairs(base.ministerBuff) do
            if v.id == "b62" then
                return math.floor(v.v)
            end
        end
    end
    return 0
end

-- 显示天赋
function heroMinisterVoApi:showTFInfo(layerNum, vo, six)
  require "luascript/script/game/scene/gamedialog/heroDialog/heroMinister/heroMinisterTFInfo"
  local sd=heroMinisterTFInfo:new()
  sd:init(layerNum+1, vo, six)
end

-- 显示属性
function heroMinisterVoApi:showSXInfo(layerNum, vo)
  require "luascript/script/game/scene/gamedialog/heroDialog/heroMinister/heroMinisterSXInfo"
  local sd=heroMinisterSXInfo:new()
  sd:init(layerNum+1, vo)
end

-- 显示技能仓库
function heroMinisterVoApi:showSkillStoreDialog(layerNum, vo, callBack)
  require "luascript/script/game/scene/gamedialog/heroDialog/heroMinister/heroMinisterSkillStoreDialog"
  local sd=heroMinisterSkillStoreDialog:new()
  sd:init(layerNum+1, vo, callBack)
end

-- 显示升级
function heroMinisterVoApi:showLevelUpDialog(layerNum, vo, type, callBack)
  require "luascript/script/game/scene/gamedialog/heroDialog/heroMinister/heroMinisterLevelDialog"
  local sd=heroMinisterLevelDialog:new()
  sd:init(layerNum+1, vo, type, callBack)
end

-- 碎片兑换
function heroMinisterVoApi:showDHDialog(layerNum, vo, callBack)
  require "luascript/script/game/scene/gamedialog/heroDialog/heroMinister/heroMinisterDHDialog"
  local sd=heroMinisterDHDialog:new()
  sd:init(layerNum+1, vo, callBack)
end

-- 技能信息
function heroMinisterVoApi:showSkillInfoDialog(layerNum, skillId, callBack, mid, isShow)
  require "luascript/script/game/scene/gamedialog/heroDialog/heroMinister/heroMinisterSkillInfoDialog"
  local sd=heroMinisterSkillInfoDialog:new()
  sd:init(layerNum+1, skillId, callBack, mid, isShow)
end

-- 分解
function heroMinisterVoApi:showFJDialog(layerNum, id, callBack)
  require "luascript/script/game/scene/gamedialog/heroDialog/heroMinister/heroMinisterFJDialog"
  local sd=heroMinisterFJDialog:new()
  sd:init(layerNum+1, id, callBack)
end

-- 设置内政官
function heroMinisterVoApi:showSetDialog(layerNum, dataTb)
  require "luascript/script/game/scene/gamedialog/heroDialog/heroMinister/heroMinisterSetDialog"
  local sd=heroMinisterSetDialog:new()
  sd:init(layerNum+1, dataTb)
end

-- 显示奖励界面
function heroMinisterVoApi:showReward(layerNum, callBack)
  require "luascript/script/game/scene/gamedialog/heroDialog/heroMinister/heroMinisterRewardDialog"
  local sd=heroMinisterRewardDialog:new()
  sd:init(layerNum+1, callBack)
end
