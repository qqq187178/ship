
function XXL_getLayer()
    return CCLayer:create()
end

function XXL_getWrapLb(parent, posTb, str, fsize, width, ptb)
	return G_addWrapLb(parent, posTb, str, fsize, width, ptb)
end

function XXL_getPro(parent, posTb, picPro, picBkg, curNum, maxNum, ptb)
	return G_addPro(parent, posTb, picPro, picBkg, curNum, maxNum, ptb)
end

function XXL_getScale9Sp(parent, posTb, pic, rect, sizeMake, ptb)
	return G_addScale9Sp(parent, posTb, pic, rect, sizeMake, ptb)
end

function XXL_getBtn(parent, layerNum, posTb, btnStr, btnImg1, btnImg2, callFun, ptb)
	return G_addBtn(parent, layerNum, posTb, btnStr, btnImg1, btnImg2, callFun, ptb)
end

function XXL_getLb(parent, posTb, str, fsize, ptb)
    return G_addLb(parent, posTb, str, fsize, ptb)
end

function XXL_getBatchNode(pngPath)
    return CCSpriteBatchNode:create(pngPath)
end

function XXL_getSp(parent, posTb, pic, ptb)
    return G_addSp(parent, posTb, pic, ptb)
end

function XXL_getW(sp)
	return sp:getContentSize().width
end

function XXL_getH(sp)
	return sp:getContentSize().height
end

function XXL_setA(sp, ans)
	return sp:setAnchorPoint(ans)
end

function XXL_setP(sp, pos)
	return sp:setPosition(pos)
end

function XXL_getPx(sp)
	return sp:getPositionX()
end

function XXL_getPy(sp)
	return sp:getPositionY()
end

function XXL_getCenterP(sp, sx, sy)
	local w=XXL_getW(sp)
	local h=XXL_getH(sp)
	local sx=sx and sx or 0
	local sy=sy and sy or 0
	return ccp(w*0.5+sx, h*0.5+sy)
end

function XXL_getCx(sp)
	return sp:getContentSize().width*0.5
end

function XXL_getCy(sp)
	return sp:getContentSize().height*0.5
end

function XXL_getRect(x, y, w, h)
	return CCRect(x, y, w, h)
end

function XXL_getTv(parent, posTb, layerNum, sizeMake, callFun, moveFun, cellH, len, ptb)
	return G_addTv(parent, posTb, layerNum, sizeMake, callFun, moveFun, cellH, len, ptb)
end

function XXL_setBF(sp, src, dst)
	src=src or GL_ONE
	dst=dst or GL_ONE
	local frame,animation
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=src
    blendFunc.dst=dst
    sp:setBlendFunc(blendFunc)
end