heroMinisterVo = {
    cfg=nil,
    mid=nil,
    quality=1,
    name="", --名字
    type="", --类型
    lv=0, --级别
    qdNum=0, --强度
    isHave=false, --是否拥有
    starNum=0, --当前星级
    skillId=nil, --技能id
    skillLv=1, --技能等级
    tfIdTb={}, --天赋
    sxTb={}, --属性
    nextLvSxTb={}, --属性
    icon=nil,
    bid=nil, --委任的建筑id
    headPic=nil, --头像
    fid=nil, --碎片id
    sortIdx=0, --排序用
    sortIdx2=0,--设置界面排序用
    nextStarSxTb=0,
    maxSxNum=0,
    maxLv=ministerCfg.ministerMaxLv, --最大级别
    maxStar=ministerCfg.ministerMaxStar, --最大星级
    maxSkillLv=ministerCfg.skillMaxLv --最大技能等级
}

function heroMinisterVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function heroMinisterVo:initVo(mid, info, skillTb)
    local cfg=ministerCfg.ministerList[mid]
    self.mid=cfg.mid
    self.quality=cfg.quality
    self.fid=cfg.fid
    self.type=cfg.attrType

    self.tfIdTb=cfg.eid
    self.name=cfg.name
    self.desc=cfg.desc
    self.icon=cfg.icon
    self.cfg=cfg
    self.headPic=cfg.icon2
    self.fid=ministerCfg.ministerList[mid].fid
    self.maxSxNum=ministerCfg.attrMaxValue[cfg.quality] --属性上限值


    self.isHave=info[1]~=nil --是否拥有
    self.lv=info[1] or 1 --等级
    self.starNum=info[2] or 0 --星级
    self.skillId=info[3] and info[3]~="0" and info[3] or nil --技能
    self.bid=info[4] and info[4]~="0" and info[4] or nil --建筑

    if self.isHave==true then
        for k,v in pairs(skillTb) do
            if v[2]==mid then
                self.skillLv=v[1]
            end
        end
    end

    self.qdNum=heroMinisterVoApi:getQD(self)
    self.sortIdx=1000000000000*self.quality
    if self.isHave==true then
        self.sortIdx=10*self.sortIdx
    end
    self.sortIdx=self.sortIdx+self.qdNum
    self.sortIdx2=self.sortIdx

    local curNum=heroMinisterVoApi:getBagNum(self.fid)
    local maxNum=ministerCfg.mFragmentList[self.fid].needNums
    if curNum>=maxNum and self.isHave==false then
        self.sortIdx=self.sortIdx*100
    end
    self:getSX()
end

-- 获取内政官属性值
function heroMinisterVo:getSX()
    local cfg=ministerCfg.ministerList[self.mid]
    --内政官每种属性值=属性基础值（ministerList中initAttrValue字段）*（品质对应等级属性系数（ministerLevelList中attrParam字段）+品质对应星级属性系数（ministerStarList中attrParam字段））
    local attrParam_lv=ministerCfg.ministerLevelList[self.lv]["attrParam"..self.quality] or 1
    local attrParam_nextLv=attrParam_lv
    if self.lv<ministerCfg.ministerMaxLv then
        attrParam_nextLv=ministerCfg.ministerLevelList[self.lv+1]["attrParam"..self.quality] or 1
    end
    local attrParam_star=0
    if self.starNum>0 then
        attrParam_star=ministerCfg.ministerStarList[self.starNum]["attrParam"..self.quality] or 0
    end
    local attrParam_nextStar=0
    if self.starNum<ministerCfg.ministerMaxStar then
        attrParam_nextStar=ministerCfg.ministerStarList[self.starNum+1]["attrParam"..self.quality] or 0
    end
    self.sxTb={
                cfg.initAttrValue1*(attrParam_lv+attrParam_star),
                cfg.initAttrValue2*(attrParam_lv+attrParam_star),
                cfg.initAttrValue3*(attrParam_lv+attrParam_star)
            }

    self.nextLvSxTb={
                cfg.initAttrValue1*(attrParam_nextLv+attrParam_star),
                cfg.initAttrValue2*(attrParam_nextLv+attrParam_star),
                cfg.initAttrValue3*(attrParam_nextLv+attrParam_star)
            }
    self.nextStarSxTb={
                cfg.initAttrValue1*(attrParam_lv+attrParam_nextStar),
                cfg.initAttrValue2*(attrParam_lv+attrParam_nextStar),
                cfg.initAttrValue3*(attrParam_lv+attrParam_nextStar)
            }
end


