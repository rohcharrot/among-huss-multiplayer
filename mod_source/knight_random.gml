kr_state = irandom_range(1, 2000000000);
kr_next = function()
{
    kr_state = (kr_state * 16807) % 2147483647;
    return kr_state / 2147483647;
};
kr_random = function(arg0)
{
    return kr_next() * arg0;
};
kr_range = function(arg0, arg1)
{
    return arg0 + (kr_next() * (arg1 - arg0));
};
kr_irandom = function(arg0)
{
    return min(arg0, floor(kr_next() * (arg0 + 1)));
};
kr_choose = function()
{
    return argument[kr_irandom(argument_count - 1)];
};
