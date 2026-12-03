
xxlCellEff={}

function xxlCellEff:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.effLayer=nil
    return nc
end

function xxlCellEff:setEffLayer(layer)
	self.effLayer=layer
end

function xxlCellEff:getEffLayer()
	return self.effLayer
end

function xxlCellEff:ins()
    if self.instance == nil then
        self.instance = self:new()
    end
    return self.instance
end

function xxlCellEff:getSpecialEff(vo)
    local eff=G_addOneEff(self.effLayer, ccp(vo.tSx, vo.tSy), 10, "xxl_ts_", {anchorCcp=ccp(0.5,0.5), delay=0.1})
    local effSp=XXL_getSp(eff, XXL_getCenterP(eff), "xxl_tsImg_"..vo:getType2()..".png", {anchorCcp=ccp(0.5,0.5)})

    XE_setBlend(effSp)
    local fade1=CCFadeTo:create(0.5,130)
    local fade2=CCFadeTo:create(1,255)
    local acArr2=CCArray:create()
    acArr2:addObject(fade1)
    acArr2:addObject(fade2)
    local seq2=CCSequence:create(acArr2)
    effSp:runAction(seq2)

    return eff,effSp
end

function xxlCellEff:hide(cell, callBack)
	local vo=cell.vo
	local cellSp=cell.cellSp
	local colorType=vo.type%10

	-- 宝石自身有一个缩放	时间：0-0.07-0.14-0.27  缩放：1-0.8-1.1-1
	XE_setBlend(cellSp)
    local ccScaleTo = CCScaleTo:create(0.07, 0.8)
    local ccScaleTo1 = CCScaleTo:create(0.07, 1.1)
    local ccScaleTo2 = CCScaleTo:create(0.13, 1)
	local delayTime = CCDelayTime:create(0.18)
    local fade=CCScaleTo:create(0.01,0)
    local acArr=CCArray:create()
    acArr:addObject(ccScaleTo)
    acArr:addObject(ccScaleTo1)
    acArr:addObject(ccScaleTo2)
    acArr:addObject(delayTime)
    acArr:addObject(fade)
    local seq=CCSequence:create(acArr)
    cellSp:runAction(seq)

	-- 在宝石上层	时间：0-0.27，透明度100%-0，缩放1-1.8
    local bsSp=XXL_getSp(cellSp, XXL_getCenterP(cellSp), vo.pic, {anchorCcp=ccp(0.5,0.5)})
    XE_setBlend(bsSp)

    local fade4=CCFadeTo:create(0.27,0)
    local acArr4=CCArray:create()
    acArr4:addObject(fade4)
    local seq4=CCSequence:create(acArr4)
    bsSp:runAction(seq4)

    local ccScaleTo5 = CCScaleTo:create(0.27, 1.8)
    local acArr5=CCArray:create()
    acArr5:addObject(ccScaleTo5)
    local seq5=CCSequence:create(acArr5)
    bsSp:runAction(seq5)


    -- kuang，oneone模式，上层	时间：0-0.13-0.27-0.4-0.53.透明度：0-100%-50%-100%-0
    local kuangSp=XXL_getSp(self.effLayer, ccp(vo.tSx,vo.tSy), "xxl_kuang_"..colorType..".png", {anchorCcp=ccp(0.5,0.5), opacity=0})
    XE_setBlend(kuangSp)
    local fade1=CCFadeTo:create(0.11,255)
    local fade2=CCFadeTo:create(0.11,128)
    local fade3=CCFadeTo:create(0.11,255)
    local fade4=CCFadeTo:create(0.11,0)
    local acArr2=CCArray:create()
    acArr2:addObject(fade1)
    acArr2:addObject(fade2)
    acArr2:addObject(fade3)
    acArr2:addObject(fade4)
    local seq2=CCSequence:create(acArr2)
    kuangSp:runAction(seq2)

	-- shan，oneone模式，上层	时间：0.4-0.47-0.67.透明度：0-100%-0
    local shanSp=XXL_getSp(self.effLayer, ccp(vo.tSx,vo.tSy), "xxl_shan_"..colorType..".png", {anchorCcp=ccp(0.5,0.5), opacity=0})
    XE_setBlend(shanSp)
    local delayTime = CCDelayTime:create(0.4)
    local fade11=CCFadeTo:create(0.07,255)
    local fade12=CCFadeTo:create(0.2,0)
    local acArr3=CCArray:create()
    acArr3:addObject(fade11)
    acArr3:addObject(fade12)
    local seq3=CCSequence:create(acArr3)
    shanSp:runAction(seq3)

    local function callFun99()
        if bsSp then
            bsSp:stopAllActions()
            bsSp:removeFromParentAndCleanup(true)
            bsSp=nil
        end
        if kuangSp then
            kuangSp:stopAllActions()
            kuangSp:removeFromParentAndCleanup(true)
            kuangSp=nil
        end
        if shanSp then
            shanSp:stopAllActions()
            shanSp:removeFromParentAndCleanup(true)
            shanSp=nil
        end
        if callBack then
            callBack()
        end
    end
    XE_dealyFun(kuangSp, 0.47, callFun99)

	-- 宝石位移参考:	 时间：0-0.47-0.53 y轴变化：0-0-目标位置
	-- 大概的感觉就是0.47秒这个节点，从起点出发
end

-- 播放攻击特效，并返回被攻击怪物和伤害值
function xxlCellEff:playHitEff(cell, callBack, isEnd)
	local vo=cell.vo
    local monster=xxlMonsterMag:ins():getAttMonster(vo.mTypeTb)
   
	local hitEff=XXL_getSp(self.effLayer, ccp(vo.tSx,vo.tSy), vo.pic, {anchorCcp=ccp(0.5,0.5), childNum=2})
	local posTb=XXL_getCenterP(hitEff)
	local colorType=vo.type%10
    local attEff=G_addOneEff(hitEff, ccp(posTb.x,posTb.y-30), 10, "xxl_fs"..colorType.."_", {anchorCcp=ccp(0.5,0.5)})
    local attSp=XXL_getSp(hitEff, posTb, "xxl_fsp_"..colorType..".png", {anchorCcp=ccp(0.5,0.5)})

	local ty=monster and monster.vo.tSy or G_SH+100
	local playTime=math.random(3, 8)/10
    print("playTime........", playTime)
	local function callFun()
		if attEff then
            attEff:stopAllActions()
            attEff:removeFromParentAndCleanup(true)
            attEff=nil
        end

        if attSp then
            attSp:removeFromParentAndCleanup(true)
            attSp=nil
        end

		if hitEff then
			hitEff:stopAllActions()
			hitEff:removeFromParentAndCleanup(true)
			hitEff=nil
			if callBack then
				callBack(cell, monster, isEnd)
			end
		end
	end
	XE_moveInOutTo(hitEff, ccp(vo.tSx, ty+80), playTime, callFun)
end

function xxlCellEff:dispose( ... )
    self.instance=nil
    self=nil
end